'use strict';
const {test} = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const {spawnSync} = require('node:child_process');

// These tests execute real Bash and jq, with kubectl replaced by a fixture.
for (const executable of ['bash', 'jq']) {
  const check = spawnSync(executable, ['--version'], {encoding: 'utf8'});
  if (check.error || check.status !== 0) {
    throw new Error('Missing or unusable test prerequisite: ' + executable +
      '. Install Bash and jq (Fedora: sudo dnf install jq; Debian/Ubuntu: sudo apt install jq). ' +
      'See docs/ckad-static-checks.md.');
  }
}

const root = path.resolve(__dirname, '../facilitator/assets/exams/ckad');
function grade(exam, script, resource, expected, apiFailure = false) {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'ckad-validator-'));
  try {
    fs.writeFileSync(path.join(dir, 'resource.json'), JSON.stringify(resource));
    fs.writeFileSync(path.join(dir, 'kubectl'), '#!/bin/bash\nif [[ "$MOCK_FAILURE" == 1 ]]; then exit 1; fi\ncat "$MOCK_RESOURCE"\n', {mode: 0o755});
    const result = spawnSync('bash', [path.join(root, exam, 'scripts/validation', script)], {
      encoding: 'utf8',
      env: {...process.env, PATH: dir + path.delimiter + process.env.PATH, MOCK_RESOURCE: path.join(dir, 'resource.json'), MOCK_FAILURE: apiFailure ? '1' : '0'}
    });
    assert.ifError(result.error);
    assert.equal(result.status, expected ? 0 : 1, script + '\n' + result.stdout + '\n' + result.stderr);
  } finally {
    fs.rmSync(dir, {recursive: true, force: true});
  }
}
const pod = (...containers) => ({spec: {containers}});
const nginx = (fields = {}) => ({name: 'nginx', image: 'nginx', ...fields});
const probe = (handler, period, delay, port = 80) => ({[handler]: {port, ...(handler === 'httpGet' ? {path: '/'} : {})}, periodSeconds: period, initialDelaySeconds: delay});

test('001 Q2 creation credit remains independent of hostPath/class', () => {
  const pv = {spec: {hostPath: {path: '/wrong'}, storageClassName: 'wrong'}};
  grade('001','q2_s1_validate_pv_created.sh',pv,true);
  grade('001','q2_s5_validate_pv_path_and_class.sh',pv,false);
  grade('001','q2_s5_validate_pv_path_and_class.sh',{spec:{hostPath:{path:'/mnt/data'},storageClassName:'fast-storage'}},true);
  grade('001','q2_s1_validate_pv_created.sh',pv,false,true);
});
test('001 Q12 HTTP and TCP probes accept numeric and named ports, reject wrong type or period', () => {
  const live='q12_s2_validate_liveness_probe.sh', ready='q12_s3_validate_readiness_probe.sh';
  grade('001',live,pod(nginx({livenessProbe:probe('httpGet',15,30)})),true);
  grade('001',live,pod(nginx({livenessProbe:probe('httpGet',10,30)})),false);
  grade('001',ready,pod(nginx({readinessProbe:probe('tcpSocket',10,5)})),true);
  grade('001',ready,pod(nginx({ports:[{name:'web',containerPort:80}],readinessProbe:probe('tcpSocket',10,5,'web')})),true);
  grade('001',ready,pod(nginx({ports:[{containerPort:80}],readinessProbe:probe('httpGet',10,5)})),false);
  grade('001',ready,pod(nginx({ports:[{name:'web',containerPort:8080}],readinessProbe:probe('tcpSocket',10,5,'web')})),false);
  grade('001',ready,pod(nginx({readinessProbe:probe('tcpSocket',5,5)})),false);
  grade('001',ready,pod(nginx()),false,true);
});
test('002 Q2 main container may read only; sidecar must write to same full volume', () => {
  const mount = {name:'log-volume',mountPath:'/var/shared-logs'};
  const make = (main,sidecar) => ({spec:{volumes:[{name:'log-volume',emptyDir:{}}],containers:[{name:'main-container',volumeMounts:[main]},{name:'sidecar-container',volumeMounts:[sidecar]}]}});
  const s='q2_s4_validate_shared_volume.sh';
  grade('002',s,make({...mount,readOnly:true},mount),true);
  grade('002',s,make(mount,mount),true);
  grade('002',s,make(mount,{...mount,readOnly:true}),false);
  grade('002',s,make({...mount,mountPath:'/var/shared-logs-extra'},mount),false);
  grade('002',s,make({...mount,subPath:'other'},mount),false);
});
test('002 Q5 both probes resolve named ports; wrong scheme, delay or port fails', () => {
  const live='q5_s3_validate_liveness.sh',ready='q5_s4_validate_readiness.sh';
  const named={ports:[{name:'web',containerPort:80}]};
  grade('002',live,pod(nginx({...named,livenessProbe:probe('httpGet',5,10,'web')})),true);
  grade('002',ready,pod(nginx({...named,readinessProbe:probe('httpGet',3,5,'web')})),true);
  grade('002',ready,pod(nginx({readinessProbe:probe('httpGet',3,5)})),true);
  grade('002',ready,pod(nginx({readinessProbe:probe('httpGet',3,10)})),false);
  grade('002',ready,pod(nginx({ports:[{name:'web',containerPort:8080}],readinessProbe:probe('httpGet',3,5,'web')})),false);
  const https=probe('httpGet',5,10);https.httpGet.scheme='HTTPS';
  grade('002',live,pod(nginx({livenessProbe:https})),false);
  grade('002','q5_s2_validate_pod.sh',pod(nginx({image:'docker.io/library/nginx:latest'})),true);
});
test('002 Q9 deployment status and correct image are graded separately', () => {
  const d={metadata:{generation:2},spec:{replicas:3,template:{spec:{containers:[nginx({image:'nginx:1.19'})]}}},status:{observedGeneration:2,readyReplicas:3,availableReplicas:3,updatedReplicas:3,replicas:3}};
  const ready='q9_s3_validate_pods_running.sh',image='q9_s4_validate_pods_image.sh';
  grade('002',ready,d,true);
  grade('002',ready,{...d,status:{...d.status,readyReplicas:0}},false);
  grade('002',ready,{...d,status:{...d.status,observedGeneration:1}},false);
  grade('002',image,{...d,status:{}},true);
  grade('002',image,{...d,spec:{...d.spec,template:{spec:{containers:[nginx({image:'nginx:latest'})]}}}},false);
});
test('002 Q11 direct/split/shell sleep, UID override, capabilities and readiness', () => {
  const s='q11_s2_validate_pod.sh',u='q11_s3_validate_user.sh',security='q11_s4_validate_security_context.sh',ready='q11_s5_validate_pod_ready.sh';
  const base={image:'busybox:1.36',command:['sleep','3600']};
  grade('002',s,pod(base),true);
  grade('002',s,pod({...base,command:['sleep'],args:['3600']}),true);
  grade('002',s,pod({...base,command:['/bin/sh','-c'],args:['exec sleep 3600']}),true);
  grade('002',s,pod({...base,command:['sh','-c','sleep 1; sleep 3600']}),false);
  grade('002',s,pod({...base,command:['sleep','5']}),false);
  const spec={securityContext:{runAsUser:1000},containers:[base]};
  grade('002',u,{spec},true);
  grade('002',u,{spec:{...spec,containers:[{...base,securityContext:{runAsUser:0}}]}},false);
  const sc={runAsNonRoot:true,readOnlyRootFilesystem:true,capabilities:{drop:['ALL']}};
  grade('002',security,pod({...base,securityContext:sc}),true);
  grade('002',security,pod({...base,securityContext:{...sc,capabilities:{drop:['ALL'],add:['NET_BIND_SERVICE']}}}),false);
  grade('002',ready,{status:{phase:'Running',conditions:[{type:'Ready',status:'True'}]}},true);
  grade('002',ready,{status:{phase:'Running',conditions:[{type:'Ready',status:'False'}]}},false);
});
