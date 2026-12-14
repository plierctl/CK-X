# CKAD exam static checks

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

These checks do not establish that a question is solvable, that a validator
correctly grades it, or that its setup works. Live positive/negative/alternative
solution tests are a separate planned step.
