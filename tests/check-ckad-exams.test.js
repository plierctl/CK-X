'use strict';
const {test} = require('node:test');
const assert = require('node:assert/strict');
const {validateCatalog} = require('../scripts/check-ckad-exams');
const root = 'facilitator/assets/exams';
const dir = root + '/ckad/003';
function fixture() {
  const assessment = {questions: [{id: '1', namespace: 'q1', machineHostname: 'ckad9999', question: 'Create a Pod.', verification: [{id: '1', description: 'Pod exists', verificationScriptFile: 'q1_s1.sh', expectedOutput: '0', weightage: '3'}]}]};
  const data = new Map([
    [root + '/labs.json', JSON.stringify({labs: [{id: 'ckad-003', category: 'CKAD', assetPath: 'assets/exams/ckad/003', examDurationInMinutes: 120}]})],
    [dir + '/config.json', JSON.stringify({lab: 'ckad-003', workerNodes: 1, answers: 'assets/exams/ckad/003/answers.md', questions: 'assessment.json', totalMarks: 100})],
    [dir + '/assessment.json', JSON.stringify(assessment)],
    [dir + '/answers.md', '# Answer'],
    [dir + '/scripts/validation/q1_s1.sh', '#!/bin/bash\nexit 0']
  ]);
  return {assessment, data, validate: (ids = ['003']) => validateCatalog(p => { if (!data.has(p)) throw new Error('not found'); return data.get(p); }, p => data.has(p), ids),
    save: () => data.set(dir + '/assessment.json', JSON.stringify(assessment))};
}
test('valid exam accepts numeric-string weights; raw totals are advisory', () => {
  const f = fixture(), r = f.validate();
  assert.deepEqual(r.errors, []);
  assert.equal(r.summaries[0].rawPoints, 3);
  assert.equal(r.warnings.length, 1);
});
test('invalid JSON fails', () => {
  const f = fixture();
  f.data.set(dir + '/assessment.json', '{"questions": [],}');
  assert.match(f.validate().errors.join('\n'), /valid JSON/);
});
test('missing referenced validator fails', () => {
  const f = fixture();
  f.data.delete(dir + '/scripts/validation/q1_s1.sh');
  assert.match(f.validate().errors.join('\n'), /missing validator/);
});
test('old incompatible assessment schema fails', () => {
  const f = fixture();
  delete f.assessment.questions[0].verification;
  f.save();
  assert.match(f.validate().errors.join('\n'), /verification must/);
});
test('duplicate IDs and malformed weights fail', () => {
  const f = fixture(), v = f.assessment.questions[0].verification;
  v.push({...v[0], weightage: '2.5'});
  f.assessment.questions.push({...f.assessment.questions[0]});
  f.save();
  const errors = f.validate().errors.join('\n');
  assert.match(errors, /question ID must be a unique/);
  assert.match(errors, /verification ID must be a unique/);
  assert.match(errors, /weightage/);
});
test('unregistered directory fails', () => {
  assert.match(fixture().validate(['003','004']).errors.join('\n'), /unregistered CKAD exam directory 004/);
});
test('unsafe file reference fails', () => {
  const f = fixture();
  f.assessment.questions[0].verification[0].verificationScriptFile = '../q1.sh';
  f.save();
  assert.match(f.validate().errors.join('\n'), /invalid verificationScriptFile/);
});
