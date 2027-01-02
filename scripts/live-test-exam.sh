#!/bin/bash
# Test an exam against a real cluster. Use a throwaway cluster: this deletes the exam's namespaces.
#
#   scripts/live-test-exam.sh ckad/003
#
# It checks that
#   1. an exam without any answers earns no points
#   2. each answer in tests/live/<exam>-wrong-answers.md fails the grader it names
#   3. the model answers in answers.md pass every grader
#
# The model answers are the "bash" blocks under each "## Question N" heading.
#
# Needs bash, kubectl, jq and Docker, and a kubeconfig that points to the cluster.
# SKIP_GRADERS can hold a regular expression of graders to leave out.
set -u

exam=${1:?Usage: $0 <category>/<number>, for example ckad/003}
repo=$(cd "$(dirname "$0")/.." && pwd)
folder="$repo/facilitator/assets/exams/$exam"
wrong_answers="$repo/tests/live/${exam/\//-}-wrong-answers.md"
skip=${SKIP_GRADERS:-^$}
wait_seconds=${WAIT_SECONDS:-180}
problems=0
output=$(mktemp)
trap 'rm -f "$output"' EXIT

problem() {
  echo "  ❌ $1"
  sed 's/^/       /' "$output"
  problems=$((problems + 1))
}

# Print every grader as "question script", without the skipped ones.
graders() {
  jq -r --arg skip "$skip" '
    .questions[] | .id as $id | .verification[].verificationScriptFile |
    select(test($skip) | not) | "\($id) \(.)"' "$folder/assessment.json"
}

grade() {
  bash "$folder/scripts/validation/$1" > "$output" 2>&1 < /dev/null
}

setup() {
  bash "$folder/scripts/setup/q$1_setup.sh" > "$output" 2>&1 < /dev/null || problem "setup of question $1 failed"
}

# Print the bash blocks under the heading with this number. Headings are counted from 1.
bash_blocks() {
  awk -v wanted="$2" '
    /^## Question / { heading++ }
    /^```$/         { inside = 0 }
    inside          { print }
    /^```bash$/     { inside = (heading == wanted) }
  ' "$1"
}

echo "== Setting up $exam"
for question in $(jq -r '.questions[].id' "$folder/assessment.json"); do
  setup "$question"
done
sleep 10

echo "== 1. An empty exam earns no points"
while read -r question grader; do
  grade "$grader" && problem "$grader passes without an answer"
done < <(graders)

if [ -f "$wrong_answers" ]; then
  echo "== 2. Wrong answers fail"
  number=0
  while read -r question grader; do
    number=$((number + 1))
    grep -qE "$skip" <<< "$grader" && continue
    bash <(bash_blocks "$wrong_answers" "$number") > "$output" 2>&1 < /dev/null || problem "wrong answer $number does not run"
    sleep 8
    if grade "$grader"; then
      problem "$grader accepts wrong answer $number"
    else
      echo "  ✅ $grader"
      sed 's/^/       /' "$output"
    fi
    setup "$question"
  done < <(sed -n 's/^## Question \([0-9]*\): \(.*\.sh\)$/\1 \2/p' "$wrong_answers")
fi

echo "== 3. Model answers pass"
number=0
for question in $(jq -r '.questions[].id' "$folder/assessment.json"); do
  number=$((number + 1))
  grep -qE "$skip" <<< "q${question}_all" && continue
  bash <(bash_blocks "$folder/answers.md" "$number") > "$output" 2>&1 < /dev/null || problem "the answer to question $question does not run"
done
# Pods need time to start, so try each grader until it passes or the time is up.
deadline=$((SECONDS + wait_seconds))
while read -r question grader; do
  until grade "$grader"; do
    if [ "$SECONDS" -ge "$deadline" ]; then
      problem "$grader rejects the model answer"
      continue 2
    fi
    sleep 3
  done
  echo "  ✅ $grader"
done < <(graders)

echo
if [ "$problems" -gt 0 ]; then
  echo "$problems problem(s) found in $exam"
  exit 1
fi
echo "$exam passed"
