'use strict';
const assert = require('node:assert/strict');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const {spawnSync} = require('node:child_process');

for (const executable of ['bash', 'jq']) {
  const check = spawnSync(executable, ['--version'], {encoding: 'utf8'});
  if (check.error || check.status !== 0) {
    throw new Error('Missing or unusable test prerequisite: ' + executable +
      '. Install Bash and jq (Fedora: sudo dnf install jq; Debian/Ubuntu: sudo apt install jq). ' +
      'See docs/ckad-static-checks.md.');
  }
}

const root = path.resolve(__dirname, '../../facilitator/assets/exams/ckad');

// Stand-in for "kubectl get <kind> ...". It reads <kind>.json, or reports NotFound if there is none.
// It supports the jsonpath the graders use: .a.b, [0], [*] and [?(@.a.b=="value")].
const kubectl = `#!/bin/bash
file="$MOCK_DIR/$2.json"
if [[ ! -f "$file" ]]; then echo "Error from server (NotFound)" >&2; exit 1; fi
for arg in "$@"; do
  if [[ "$arg" == jsonpath=* ]]; then
    # Translate the jsonpath to jq, then print the matches separated by spaces like kubectl does.
    query=$(sed -E 's/^jsonpath=\\{(.*)\\}$/\\1/; s/\\[\\?\\(@(\\.[A-Za-z.]+)==("[^"]*"|[0-9]+|true|false)\\)\\]/[]? | select(\\1 == \\2) | /g; s/\\| +\\./| ./g; s/\\[\\*\\]/[]?/g; s/\\| *$//' <<< "$arg")
    jq -j "[$query | select(. != null) | tostring] | join(\\" \\")" "$file"
    exit
  fi
done
cat "$file"
`;

// Run a real grading script against fixtures such as {pod: {...}} and check whether it passes.
function grade(exam, script, resources, expected, label = script) {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'ckad-grader-'));
  try {
    for (const [kind, value] of Object.entries(resources)) fs.writeFileSync(path.join(dir, kind + '.json'), JSON.stringify(value));
    fs.writeFileSync(path.join(dir, 'kubectl'), kubectl, {mode: 0o755});
    const result = spawnSync('bash', [path.join(root, exam, 'scripts/validation', script)], {
      encoding: 'utf8', env: {...process.env, PATH: dir + path.delimiter + process.env.PATH, MOCK_DIR: dir}
    });
    const output = `${label}: ${script}\n${result.stdout}\n${result.stderr}`;
    assert.ifError(result.error);
    assert.doesNotMatch(result.stderr, /jq: error|compile error|syntax error/, output);
    assert.equal(result.status, expected ? 0 : 1, output);
  } finally { fs.rmSync(dir, {recursive: true, force: true}); }
}

module.exports = {grade, root};
