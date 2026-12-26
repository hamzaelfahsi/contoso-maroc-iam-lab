import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { parseCsv, runIgaCycle, formatMarkdownReport } from './iga-engine.js';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const rootDir = path.resolve(__dirname, '../..');

function readJson(relPath) {
  return JSON.parse(fs.readFileSync(path.join(rootDir, relPath), 'utf8'));
}

const hrCsv = fs.readFileSync(path.join(rootDir, 'data/hr-source-contoso-maroc.csv'), 'utf8');
const hrRecords = parseCsv(hrCsv);
const entraAccounts = readJson('data/target-entra-accounts.json');
const erpAccounts = readJson('data/target-erp-accounts.json');
const roles = readJson('sailpoint-isc-config/access-model/roles.json');
const sodPolicies = readJson('sailpoint-isc-config/access-model/sod-policies.json');
const lifecycleTransform = readJson('sailpoint-isc-config/transforms/lifecycle-state.json');
const departmentTransform = readJson('sailpoint-isc-config/transforms/department-code.json');

const report = runIgaCycle({
  hrRecords,
  targetAccounts: [...entraAccounts, ...erpAccounts],
  roles,
  sodPolicies,
  lifecycleTransform,
  departmentTransform,
});

const outDir = path.join(__dirname, '../output');
fs.mkdirSync(outDir, { recursive: true });
fs.writeFileSync(path.join(outDir, 'iga-audit-report.json'), JSON.stringify(report, null, 2), 'utf8');
fs.writeFileSync(path.join(outDir, 'iga-audit-report.md'), formatMarkdownReport(report), 'utf8');

console.log(formatMarkdownReport(report));
console.log(`Rapports générés dans : ${outDir}`);
