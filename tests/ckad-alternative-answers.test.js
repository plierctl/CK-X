'use strict';
const {test} = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const {grade, root} = require('./helpers/grade');

const SELECTS = 'q10_s3_validate_networkpolicy_exists.sh';
const INGRESS = 'q10_s4_validate_networkpolicy_ingress.sh';
const EGRESS = 'q10_s5_validate_networkpolicy_egress.sh';
const db = {metadata: {labels: {app: 'db'}}};
const role = value => ({podSelector: {matchLabels: {role: value}}});
const roleIn = (...values) => ({podSelector: {matchExpressions: [{key: 'role', operator: 'In', values}]}});
const inNamespace = (peer, name) => ({...peer, namespaceSelector: {matchLabels: {'kubernetes.io/metadata.name': name}}});
const ingress = (...from) => ({from, ports: [{port: 5432, protocol: 'TCP'}]});
const egress = (...to) => ({ports: [{port: 8080, protocol: 'TCP'}], to});
const policy = (spec = {}) => ({metadata: {name: 'policy'}, spec: {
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
});
test('002 Q10 rejects policies that allow more than required', () => {
  checkPolicies('no policy', [], [false, false, false]);
  checkPolicies('policy for another Pod', [policy({podSelector: {matchLabels: {app: 'web'}}})], [false, false, false]);
  checkPolicies('extra allow-all rule', [policy({ingress: [ingress(role('frontend')), {}]})], [true, false, true]);
  checkPolicies('additive second policy', [policy(), policy({policyTypes: ['Ingress'], ingress: [ingress(role('other'))], egress: undefined})], [true, false, true]);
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
test('image checks accept the image with or without the latest tag, and nothing else', () => {
  const check = (image, expected) => grade('002', 'q5_s2_validate_pod.sh', {pod: {spec: {containers: [{name: 'c', image}]}}}, expected, String(image));
  for (const image of ['nginx', 'nginx:latest']) check(image, true);
  for (const image of ['nginx:1.19', 'bitnami/nginx', 'ghcr.io/foo/nginx:latest', 'localhost:5000/nginx', undefined]) check(image, false);
});
test('mistakes that used to earn points now fail', () => {
  const role = (resources, verbs) => ({clusterrole: {rules: [{resources, verbs}]}});
  grade('001', 'q13_s1_validate_clusterrole.sh', role(['pods'], ['list', 'get', 'watch']), true, 'correct role');
  grade('001', 'q13_s1_validate_clusterrole.sh', role(['pods'], ['get', 'list', 'watch', 'delete']), false, 'extra verb');
  grade('001', 'q13_s1_validate_clusterrole.sh', role(['pods', 'secrets'], ['get', 'list', 'watch']), false, 'extra resource');

  const slice = (...names) => ({endpointslices: {items: [{endpoints: names.map(name => ({conditions: {ready: true}, targetRef: {name}}))}]}});
  grade('001', 'q18_s2_validate_service_selector.sh', slice('web-frontend-1'), true, 'Service with Pods');
  grade('001', 'q18_s2_validate_service_selector.sh', slice(), false, 'Service without Pods');

  const from = {podSelector: {matchLabels: {tier: 'frontend'}}}, ports = [{port: 80, protocol: 'TCP'}];
  grade('001', 'q16_s3_validate_policy_rules.sh', {networkpolicy: {spec: {ingress: [{from: [from], ports}]}}}, true, 'correct rule');
  grade('001', 'q16_s3_validate_policy_rules.sh', {networkpolicy: {spec: {ingress: [{from: [from], ports}, {}]}}}, false, 'extra allow-all rule');

  const crd = required => ({crd: {spec: {versions: [{name: 'v1alpha1', schema: {openAPIV3Schema: {properties: {spec: {
    properties: {source: {type: 'string'}, destination: {type: 'string'}}, required}}}}}]}}});
  grade('001', 'q15_s2_validate_crd_schema.sh', crd(['source', 'destination']), true, 'both required');
  grade('001', 'q15_s2_validate_crd_schema.sh', crd(['source']), false, 'one not required');

  const sidecar = (list, command, extra = {}) => {
    const volumeMounts = [{name: 'log-volume', mountPath: '/var/my-log'}];
    const spec = {containers: [{name: 'nginx', image: 'nginx', volumeMounts}]};
    (spec[list] ||= []).push({name: 'sidecar', image: 'busybox', command: ['sh', '-c', command], volumeMounts, ...extra});
    return {pod: {spec}};
  };
  const write = 'while true; do date >> /var/my-log/date.log; sleep 10; done';
  for (const script of ['q6_s1_validate_multicontainer_pod.sh', 'q6_s2_validate_shared_volume.sh']) {
    grade('001', script, sidecar('containers', write), true, 'normal container');
    grade('001', script, sidecar('initContainers', write, {restartPolicy: 'Always'}), true, 'native sidecar');
    grade('001', script, sidecar('initContainers', write), false, 'init container that never ends');
  }
  grade('001', 'q6_s2_validate_shared_volume.sh', sidecar('containers', 'sleep 3600'), false, 'nothing written');
});
