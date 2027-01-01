'use strict';
const {test} = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const {spawnSync} = require('node:child_process');

const root = path.resolve(__dirname, '../facilitator/assets/exams/ckad');

// Runs the real grader with kubectl mocked per resource kind. A missing kind behaves like NotFound.
function grade(exam, script, resources, expected, label) {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'ckad-followup-'));
  try {
    for (const [kind, value] of Object.entries(resources)) fs.writeFileSync(path.join(dir, kind + '.json'), JSON.stringify(value));
    fs.writeFileSync(path.join(dir, 'kubectl'), `#!/bin/bash
file="$MOCK_DIR/$2.json"
[[ -f "$file" ]] || { echo "NotFound" >&2; exit 1; }
for arg in "$@"; do
  if [[ "$arg" == jsonpath=* ]]; then path="\${arg#jsonpath=\\{}"; jq -r "\${path%\\}}" "$file"; exit; fi
done
cat "$file"
`, {mode: 0o755});
    const result = spawnSync('bash', [path.join(root, exam, 'scripts/validation', script)], {
      encoding: 'utf8', env: {...process.env, PATH: dir + path.delimiter + process.env.PATH, MOCK_DIR: dir}
    });
    assert.ifError(result.error);
    assert.equal(result.status, expected ? 0 : 1, `${label}: ${script}\n${result.stdout}\n${result.stderr}`);
  } finally { fs.rmSync(dir, {recursive: true, force: true}); }
}

const SELECTS = 'q10_s3_validate_networkpolicy_exists.sh';
const INGRESS = 'q10_s4_validate_networkpolicy_ingress.sh';
const EGRESS = 'q10_s5_validate_networkpolicy_egress.sh';
const db = {metadata: {labels: {app: 'db'}}};
const role = value => ({podSelector: {matchLabels: {role: value}}});
const roleIn = (...values) => ({podSelector: {matchExpressions: [{key: 'role', operator: 'In', values}]}});
const inNamespace = (peer, name) => ({...peer, namespaceSelector: {matchLabels: {'kubernetes.io/metadata.name': name}}});
const ingress = (...from) => ({from, ports: [{protocol: 'TCP', port: 5432}]});
const egress = (...to) => ({to, ports: [{protocol: 'TCP', port: 8080}]});
const policy = (spec = {}) => ({spec: {
  podSelector: {matchLabels: {app: 'db'}}, policyTypes: ['Ingress', 'Egress'],
  ingress: [ingress(role('frontend'))], egress: [egress(role('monitoring'))], ...spec}});

function checkPolicies(label, items, [selects, inOk, outOk], pod = db) {
  const resources = {networkpolicy: {items}, ...(pod ? {pod} : {})};
  grade('002', SELECTS, resources, selects, label);
  grade('002', INGRESS, resources, inOk, label);
  grade('002', EGRESS, resources, outOk, label);
}

test('002 Q10 accepts equivalent policies', () => {
  const all = [true, true, true];
  checkPolicies('single policy', [policy()], all);
  checkPolicies('policy graded before the Pod exists', [policy()], all, null);
  checkPolicies('default deny plus split policies', [
    policy({podSelector: {}, ingress: undefined, egress: undefined}),
    policy({policyTypes: ['Ingress'], egress: undefined}),
    policy({policyTypes: ['Egress'], ingress: undefined})], all);
  checkPolicies('matchExpressions peers', [policy({ingress: [ingress(roleIn('frontend'))], egress: [egress(roleIn('monitoring'))]})], all);
  checkPolicies('explicit own namespace', [policy({ingress: [ingress(inNamespace(role('frontend'), 'networking'))], egress: [egress(inNamespace(role('monitoring'), 'networking'))]})], all);
});
test('002 Q10 rejects policies that allow more than required', () => {
  checkPolicies('no policy', [], [false, false, false]);
  checkPolicies('policy for another Pod', [policy({podSelector: {matchLabels: {app: 'web'}}})], [false, false, false]);
  checkPolicies('extra allow-all rule', [policy({ingress: [ingress(role('frontend')), {}]})], [true, false, true]);
  checkPolicies('additive second policy', [policy(), policy({ingress: [ingress(role('other'))]})], [true, false, true]);
  checkPolicies('extra role in expression', [policy({ingress: [ingress(roleIn('frontend', 'other'))]})], [true, false, true]);
  checkPolicies('other namespace', [policy({ingress: [ingress(inNamespace(role('frontend'), 'default'))]})], [true, false, true]);
  checkPolicies('all namespaces', [policy({ingress: [ingress({...role('frontend'), namespaceSelector: {}})]})], [true, false, true]);
  checkPolicies('empty podSelector peer', [policy({ingress: [ingress({podSelector: {}})]})], [true, false, true]);
  checkPolicies('egress not isolated', [policy({policyTypes: ['Ingress']})], [true, true, false]);
  checkPolicies('no ports', [policy({egress: [{to: [role('monitoring')]}]})], [true, true, false]);
});
test('002 Q4 accepts every valid ConfigMap environment form', () => {
  const script = 'q4_s4_validate_pod_configmap.sh';
  const pod = container => ({pod: {spec: {containers: [container]}}});
  const cm = {configMapRef: {name: 'app-config'}}, secret = {secretRef: {name: 'app-secret'}};
  const key = name => ({name, valueFrom: {configMapKeyRef: {name: 'app-config', key: name}}});
  const check = (label, container, expected) => grade('002', script, pod(container), expected, label);
  check('envFrom', {envFrom: [cm]}, true);
  check('ConfigMap then Secret', {envFrom: [cm, secret]}, true);
  check('Secret then ConfigMap', {envFrom: [secret, cm]}, true);
  check('explicit keys', {env: ['DB_HOST', 'DB_PORT', 'DB_NAME'].map(key)}, true);
  check('missing key', {env: ['DB_HOST', 'DB_PORT'].map(key)}, false);
  check('literal values', {env: [{name: 'DB_HOST', value: 'mysql'}, {name: 'DB_PORT', value: '3306'}, {name: 'DB_NAME', value: 'myapp'}]}, false);
  check('overriding ConfigMap', {envFrom: [cm, {configMapRef: {name: 'other'}}]}, false);
  check('Secret only', {envFrom: [secret]}, false);
});
test('001 Q10 a correct Secret passes', () => {
  const secret = values => ({secret: {data: Object.fromEntries(Object.entries(values).map(([k, v]) => [k, Buffer.from(v).toString('base64')]))}});
  const script = 'q10_s1_validate_secret.sh';
  grade('001', script, secret({username: 'admin', password: 'securepass', random: 'true'}), true, 'correct');
  grade('001', script, secret({username: 'admin', password: 'securepass', random: 'false'}), false, 'wrong value');
  grade('001', script, secret({username: 'admin', password: 'wrong', random: 'true'}), false, 'wrong password');
});
test('001 Q8 only a limit on the container causing the load counts', () => {
  const limits = cpu => ({resources: {limits: {cpu, memory: '50Mi'}}});
  const pod = (busy, other) => ({pod: {status: {phase: 'Running'}, spec: {containers: [{name: 'cpu-consumer', resources: {}, ...busy}, {name: 'normal-container', resources: {}, ...other}]}}});
  const script = 'q8_s1_validate_cpu_limits.sh';
  grade('001', script, pod(limits('100m')), true, 'right container');
  grade('001', script, pod(limits('100m'), limits('100m')), true, 'both containers');
  grade('001', script, pod({}, limits('100m')), false, 'wrong container');
  grade('001', script, pod(), false, 'no limits');
});
test('001 Q17 and Q18 workloads listen on the port the questions target', () => {
  for (const question of ['q17', 'q18']) {
    const setup = fs.readFileSync(path.join(root, '001/scripts/setup', question + '_setup.sh'), 'utf8');
    assert.match(setup, /containerPort: 8080\b/, question);
    assert.match(setup, /listen 8080;/, question);
  }
});
