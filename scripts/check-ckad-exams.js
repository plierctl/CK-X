#!/usr/bin/env node
'use strict';

function validateCatalog(read, exists, examIds) {
  const root = 'facilitator/assets/exams';
  const errors = [], warnings = [], summaries = [], scripts = new Set();
  function fail(path, msg) { errors.push(`${path}: ${msg}`); }
  function json(path) {
    try { return JSON.parse(read(path)); }
    catch (err) { fail(path, `cannot read valid JSON: ${err.message}`); return null; }
  }
  const catalog = json(`${root}/labs.json`);
  if (!catalog || !Array.isArray(catalog.labs)) {
    if (catalog) fail(`${root}/labs.json`, 'labs must be an array');
    return {errors, warnings, summaries, scripts: []};
  }
  const labs = catalog.labs.filter(l => l && l.category === 'CKAD');
  const registered = new Set();
  for (const lab of labs) {
    const id = typeof lab.id === 'string' && /^ckad-\d+$/.test(lab.id) ? lab.id.slice(5) : null;
    if (!id) { fail(`${root}/labs.json`, `invalid CKAD lab id ${lab.id}`); continue; }
    if (registered.has(id)) { fail(`${root}/labs.json`, `duplicate CKAD lab ${lab.id}`); continue; }
    registered.add(id);
    if (lab.assetPath !== `assets/exams/ckad/${id}`) fail(`${root}/labs.json`, `unexpected assetPath for ${lab.id}`);
    if (!Number.isInteger(lab.examDurationInMinutes) || lab.examDurationInMinutes <= 0) fail(`${root}/labs.json`, `invalid exam duration for ${lab.id}`);
  }
  for (const id of examIds) if (!registered.has(id)) fail(`${root}/labs.json`, `unregistered CKAD exam directory ${id}`);
  for (const id of registered) {
    const dir = `${root}/ckad/${id}`;
    if (!examIds.includes(id)) fail(dir, 'registered exam directory missing');
    const config = json(`${dir}/config.json`);
    if (!config) continue;
    if (config.lab !== `ckad-${id}`) fail(`${dir}/config.json`, 'lab ID must match its directory');
    if (config.questions !== 'assessment.json') fail(`${dir}/config.json`, 'expected questions = assessment.json');
    if (config.answers !== `assets/exams/ckad/${id}/answers.md` || !exists(`${dir}/answers.md`)) fail(`${dir}/config.json`, 'expected a local answers.md');
    if (!Number.isInteger(config.workerNodes) || config.workerNodes < 1 || config.workerNodes > 2) fail(`${dir}/config.json`, 'workerNodes must be 1 or 2');
    if (!Number.isInteger(config.totalMarks) || config.totalMarks <= 0) fail(`${dir}/config.json`, 'totalMarks must be a positive integer');
    const file = `${dir}/assessment.json`;
    const assessment = json(file);
    if (!assessment) continue;
    if (!Array.isArray(assessment.questions) || !assessment.questions.length) { fail(file, 'questions must be a non-empty array'); continue; }
    const questionIds = new Set();
    let total = 0, count = 0;
    for (const question of assessment.questions) {
      if (!question || typeof question !== 'object') { fail(file, 'invalid question object'); continue; }
      const where = `${file} question ${question.id}`;
      const qid = String(question.id);
      if (!/^[1-9]\d*$/.test(qid) || questionIds.has(qid)) fail(where, 'question ID must be a unique positive integer');
      questionIds.add(qid);
      for (const key of ['namespace', 'machineHostname', 'question']) if (typeof question[key] !== 'string' || !question[key].trim()) fail(where, `missing ${key}`);
      if (!Array.isArray(question.verification) || !question.verification.length) { fail(where, 'verification must be a non-empty array'); continue; }
      const stepIds = new Set();
      for (const step of question.verification) {
        if (!step || typeof step !== 'object') { fail(where, 'invalid verification object'); continue; }
        count++;
        const location = `${where} step ${step.id}`;
        const sid = String(step.id);
        if (!/^\d+$/.test(sid) || stepIds.has(sid)) fail(location, 'verification ID must be a unique non-negative integer within the question');
        stepIds.add(sid);
        if (typeof step.description !== 'string' || !step.description.trim()) fail(location, 'missing description');
        const weight = typeof step.weightage === 'number' || (typeof step.weightage === 'string' && /^\d+$/.test(step.weightage)) ? Number(step.weightage) : NaN;
        if (!Number.isSafeInteger(weight) || weight <= 0) fail(location, 'weightage must be a positive integer');
        else total += weight;
        if (String(step.expectedOutput) !== '0') fail(location, 'current grading engine expects exit code 0');
        const name = step.verificationScriptFile;
        if (typeof name !== 'string' || !/^[A-Za-z0-9_-]+\.sh$/.test(name)) { fail(location, 'invalid verificationScriptFile'); continue; }
        const path = `${dir}/scripts/validation/${name}`;
        if (!exists(path)) fail(location, `missing validator ${path}`);
        else scripts.add(path);
      }
    }
    // CK-X currently normalizes using the sum of verification weights rather than totalMarks.
    if (total !== config.totalMarks) warnings.push(`${dir}: ${total} raw points differ from configured totalMarks ${config.totalMarks}; engine normalizes to a percentage`);
    summaries.push({id: `ckad-${id}`, questions: assessment.questions.length, checks: count, rawPoints: total});
  }
  return {errors, warnings, summaries, scripts: [...scripts]};
}

module.exports = {validateCatalog};

if (require.main === module) {
  const fs = require('node:fs');
  const path = require('node:path');
  const {spawnSync} = require('node:child_process');
  const repo = path.resolve(__dirname, '..');
  const read = p => fs.readFileSync(path.join(repo, p), 'utf8');
  const exists = p => { try { return fs.statSync(path.join(repo, p)).isFile(); } catch { return false; } };
  const examRoot = 'facilitator/assets/exams/ckad';
  const ids = fs.readdirSync(path.join(repo, examRoot), {withFileTypes: true})
    .filter(e => e.isDirectory() && /^\d+$/.test(e.name)).map(e => e.name);
  const result = validateCatalog(read, exists, ids);
  // Setup scripts are discovered by the runtime, not referenced by assessment.json.
  const scripts = new Set(result.scripts);
  for (const id of ids) {
    const setup = examRoot + '/' + id + '/scripts/setup';
    if (fs.existsSync(path.join(repo, setup))) {
      for (const name of fs.readdirSync(path.join(repo, setup))) {
        if (/^q.*_setup\.sh$/.test(name)) scripts.add(setup + '/' + name);
      }
    }
  }
  for (const file of scripts) {
    const syntax = spawnSync('bash', ['-n', path.join(repo, file)], {encoding: 'utf8'});
    if (syntax.status !== 0) result.errors.push(file + ': Bash syntax check failed: ' + (syntax.stderr || syntax.error || 'unknown error'));
  }
  for (const s of result.summaries) console.log(s.id + ': ' + s.questions + ' questions, ' + s.checks + ' checks, ' + s.rawPoints + ' raw points');
  for (const w of result.warnings) console.warn('WARNING: ' + w);
  for (const e of result.errors) console.error('ERROR: ' + e);
  if (result.errors.length) process.exitCode = 1;
  else console.log('CKAD static checks passed (' + scripts.size + ' shell scripts checked)');
}
