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

Every grader is a standalone bash script that can be read from top to bottom.
It gets each value with `kubectl`, compares them in one `if`, and prints what it found:

```sh
#!/bin/bash

# Validate that the Pod uses the nginx image
IMAGE=$(kubectl get pod probes-pod -n observability -o jsonpath='{.spec.containers[0].image}' 2>/dev/null)

if [[ "$IMAGE" == "nginx" || "$IMAGE" == "nginx:latest" ]]; then
    exit 0
else
    echo "Pod 'probes-pod' does not use the correct image."
    echo "Found image: $IMAGE (expected: nginx)"
    exit 1
fi
```

- Do not share helper files between graders. A little repetition is easier to read.
- Write out the resource name and namespace, so that a command can be copied and run by hand.
- Short pipes are fine, and so is jq. When a chain gets hard to follow, split it into steps and
  save each result in a variable with a clear name.
- To check a list of rules, compare the whole value with the expected one,
  as in `ckad/002/scripts/validation/q10_s4_validate_networkpolicy_ingress.sh`.
- Check what the question asks for, and fail if it is not there. Do not print a warning and pass.

## Live tests

`scripts/live-test-exam.sh ckad/003` runs an exam on a real cluster. Use a throwaway one,
because the script deletes and recreates the exam's namespaces. It checks that:

1. An exam without answers earns no points.
2. Plausible mistakes, listed in `tests/live/ckad-003-wrong-answers.md`, fail.
3. The model answers in `answers.md` pass every grader.

To support this, a new exam needs setup scripts that can be run again, and `answers.md` needs
one `## Question N` heading per question, with the solution in `bash` blocks. Mark commands that
should not run automatically as `text`.
