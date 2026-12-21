/**
 * Read-only audit of the tag conventions (see README, "QualityHub integration").
 * Lists scenarios without a @TC-<number> tag and scenarios without @regression.
 * Tags on the Feature line and on a Rule are inherited by the scenarios below them.
 *
 * Usage: node scripts/audit-tags.js [--json]
 * Exit code is always 0 (it only reports).
 */
const fs = require('fs');
const path = require('path');

const root = path.join(__dirname, '..', 'tests', 'features');

function walk(dir) {
  return fs.readdirSync(dir, { withFileTypes: true }).flatMap((e) => {
    const full = path.join(dir, e.name);
    if (e.isDirectory()) return walk(full);
    return e.name.endsWith('.feature') ? [full] : [];
  });
}

function parse(file) {
  const lines = fs.readFileSync(file, 'utf8').split(/\r?\n/);
  const scenarios = [];
  let featureTags = [];
  let pending = [];
  let seenFeature = false;
  lines.forEach((raw, i) => {
    const line = raw.trim();
    if (line.startsWith('#') || !line) return;
    if (line.startsWith('@')) {
      pending.push(...line.split(/\s+/).filter((t) => t.startsWith('@')));
      return;
    }
    if (/^Feature:/.test(line)) {
      featureTags = pending;
      seenFeature = true;
    } else if (/^(Scenario Outline|Scenario Template|Scenario|Example):/.test(line) && seenFeature) {
      scenarios.push({
        file: path.relative(path.join(__dirname, '..'), file).replace(/\\/g, '/'),
        line: i + 1,
        name: line.replace(/^[^:]+:\s*/, ''),
        tags: [...featureTags, ...pending],
      });
    }
    pending = [];
  });
  return scenarios;
}

const all = walk(root).sort().flatMap(parse);
const hasTc = (s) => s.tags.some((t) => /^@TC-\d+$/i.test(t));
const hasReg = (s) => s.tags.includes('@regression');
const noTc = all.filter((s) => !hasTc(s));
const noReg = all.filter((s) => !hasReg(s));

if (process.argv.includes('--json')) {
  console.log(JSON.stringify({ total: all.length, missingTc: noTc, missingRegression: noReg }, null, 2));
} else {
  const show = (title, list) => {
    console.log(`\n${title} (${list.length})`);
    for (const s of list) console.log(`  ${s.file}:${s.line}  ${s.name}`);
  };
  show('Scenarios missing a @TC-<number> tag', noTc);
  show('Scenarios missing @regression', noReg);
  console.log('\nSummary');
  const files = [...new Set(all.map((s) => s.file))];
  for (const f of files) {
    const mine = all.filter((s) => s.file === f);
    console.log(`  ${f}: ${mine.length} scenarios, ${mine.filter((s) => !hasTc(s)).length} without @TC, ${mine.filter((s) => !hasReg(s)).length} without @regression`);
  }
  console.log(`  TOTAL: ${all.length} scenarios, ${noTc.length} without @TC, ${noReg.length} without @regression`);
}
