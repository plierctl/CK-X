# CKAD exam checks

## Static checks

Run from the repository root (Node.js 22 and Bash required; no Kubernetes cluster):

```sh
node --test tests/check-ckad-exams.test.js
node scripts/check-ckad-exams.js
```

The checks validate the CKAD lab registry, JSON files, required assessment fields,
unique IDs, positive verification weights, referenced scripts, and Bash syntax.
They run automatically on relevant pull requests. A difference between raw points
and config.totalMarks is reported as a warning: the current engine calculates
percentages from the sum of verification weights. New exams should nevertheless
aim for 100 raw points, distributed according to the public curriculum.

## Validator regression tests

The regression tests require Node.js 22, Bash and jq on PATH. The test runner
mocks kubectl, but executes the actual Bash grading scripts and jq expressions.
Docker, kubectl and a Kubernetes cluster are not required.

Install jq if it is not already available:

```sh
# Fedora
sudo dnf install jq

# Debian/Ubuntu
sudo apt install jq
```

Run all local tests and the static checker:

```sh
node --test tests/*.test.js
node scripts/check-ckad-exams.js
```

Or run only the validator regression tests:

```sh
node --test tests/ckad-validator-regressions.test.js
```

GitHub Actions explicitly installs jq before running the tests. The CK-X jumphost
image already includes jq.

Static checks validate the exam structure. Regression tests exercise selected
grading scripts with positive, negative and alternative-solution fixtures.
Neither establishes that an exercise is solvable or that its setup and reference
answer work in a live cluster. Live Kubernetes acceptance testing is still needed.

## Writing readable graders

Graders in the CKAD exams can use the helpers in
`scripts/validation/common.sh`. Each check is one line: what, expected, actual.

```sh
#!/bin/bash
# Question 5, step 2: the Pod uses the nginx image
source "$(dirname "$0")/common.sh"

target pod probes-pod -n observability
check "image" "nginx" "$(image_field .spec.containers[0].image)"
finish
```

- Prefer one `check` per requirement over one long expression.
- jq is fine when jsonpath cannot do the job. Avoid long chains: split the logic into
  short, named, commented functions, as in `ckad/002/scripts/validation/q10_networkpolicy.jq`.
- Keep `common.sh` identical in all CKAD exams. Each exam is packaged separately, and a test
  checks that the copies match.

## Live tests

`scripts/live-test-exam.sh ckad/003` runs an exam on a real cluster. Use a throwaway one,
because the script deletes and recreates the exam's namespaces. It checks that:

1. An exam without answers earns no points.
2. Plausible mistakes, listed in `tests/live/ckad-003-wrong-answers.md`, fail.
3. The model answers in `answers.md` pass every grader.

To support this, a new exam needs setup scripts that can be run again, and `answers.md` needs
one `## Question N` heading per question, with the solution in `bash` blocks. Mark commands that
should not run automatically as `text`.
