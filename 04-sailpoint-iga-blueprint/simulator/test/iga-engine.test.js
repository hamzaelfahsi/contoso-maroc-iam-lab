import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { parseCsv, runIgaCycle } from '../src/iga-engine.js';
import { createScimServer } from '../src/scim-server.js';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const rootDir = path.resolve(__dirname, '../..');

function readJson(relPath) {
  return JSON.parse(fs.readFileSync(path.join(rootDir, relPath), 'utf8'));
}

test('Moteur IGA détecte SoD, Leaver actif, orphelin, Mover et anomalies RH', () => {
  const hrCsv = fs.readFileSync(path.join(rootDir, 'data/hr-source-contoso-maroc.csv'), 'utf8');
  const report = runIgaCycle({
    hrRecords: parseCsv(hrCsv),
    targetAccounts: [
      ...readJson('data/target-entra-accounts.json'),
      ...readJson('data/target-erp-accounts.json'),
    ],
    roles: readJson('sailpoint-isc-config/access-model/roles.json'),
    sodPolicies: readJson('sailpoint-isc-config/access-model/sod-policies.json'),
    lifecycleTransform: readJson('sailpoint-isc-config/transforms/lifecycle-state.json'),
    departmentTransform: readJson('sailpoint-isc-config/transforms/department-code.json'),
  });

  // SOD-001 sur Karim Bennani (CM-1006)
  assert.equal(report.sodViolations.length, 1);
  assert.equal(report.sodViolations[0].policyId, 'SOD-001');
  assert.equal(report.sodViolations[0].employeeId, 'CM-1006');

  // Leaver encore actif dans ERP-Finance (CM-1010 Tariq Zaki)
  assert.equal(report.activeLeaverAlerts.length, 1);
  assert.equal(report.activeLeaverAlerts[0].employeeId, 'CM-1010');
  assert.equal(report.activeLeaverAlerts[0].source, 'ERP-Finance');

  // Compte orphelin Entra ID
  assert.equal(report.orphanAccounts.length, 1);
  assert.equal(report.orphanAccounts[0].identifier, 'svc-legacy-export@contosomaroc.lab');

  // Corrélation de secours email sur Yassine (CM-1003)
  assert.equal(report.correlationReview.length, 1);
  assert.equal(report.correlationReview[0].employeeId, 'CM-1003');

  // Qualité de données RH sur CM-1011 (département vide)
  assert.equal(report.dataQualityIssues.length, 1);
  assert.equal(report.dataQualityIssues[0].employeeId, 'CM-1011');

  // Mover Jean Dupont (CM-1009) : retrait Finance, ajout IT
  const jeanMove = report.jmlActions.find((a) => a.employeeId === 'CM-1009');
  assert.ok(jeanMove);
  assert.equal(jeanMove.type, 'MOVER');
  assert.ok(jeanMove.remove.includes('GG-Finance'));
  assert.ok(jeanMove.remove.includes('APP-Finance-Creator'));
  assert.ok(jeanMove.add.includes('GG-IT'));
  assert.ok(jeanMove.add.includes('APP-Helpdesk'));
});

test('Serveur SCIM 2.0 supporte cycle POST -> GET filter -> PATCH active=false -> DELETE', async () => {
  const server = createScimServer();
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  const { port } = server.address();
  const base = `http://127.0.0.1:${port}/scim/v2`;

  try {
    // 1. ServiceProviderConfig
    const cfgRes = await fetch(`${base}/ServiceProviderConfig`);
    assert.equal(cfgRes.status, 200);
    const cfg = await cfgRes.json();
    assert.equal(cfg.patch.supported, true);

    // 2. POST /Users (idempotence / création)
    const createRes = await fetch(`${base}/Users`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/scim+json' },
      body: JSON.stringify({
        externalId: 'CM-1009',
        userName: 'jean.dupont@contosomaroc.lab',
        displayName: 'Jean Dupont',
        department: 'Finance',
        active: true,
      }),
    });
    assert.equal(createRes.status, 201);
    const created = await createRes.json();
    assert.ok(created.id);

    // Doublon refusé en 409
    const dupRes = await fetch(`${base}/Users`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/scim+json' },
      body: JSON.stringify({ userName: 'jean.dupont@contosomaroc.lab' }),
    });
    assert.equal(dupRes.status, 409);

    // 3. GET avec filtre SCIM
    const filter = encodeURIComponent('userName eq "jean.dupont@contosomaroc.lab"');
    const listRes = await fetch(`${base}/Users?filter=${filter}`);
    assert.equal(listRes.status, 200);
    const list = await listRes.json();
    assert.equal(list.totalResults, 1);

    // 4. PATCH Mover + Leaver (désactivation)
    const patchRes = await fetch(`${base}/Users/${created.id}`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/scim+json' },
      body: JSON.stringify({
        schemas: ['urn:ietf:params:scim:api:messages:2.0:PatchOp'],
        Operations: [
          { op: 'replace', path: 'department', value: 'Informatique' },
          { op: 'replace', path: 'active', value: false },
        ],
      }),
    });
    assert.equal(patchRes.status, 200);
    const patched = await patchRes.json();
    assert.equal(patched.department, 'Informatique');
    assert.equal(patched.active, false);

    // 5. DELETE
    const delRes = await fetch(`${base}/Users/${created.id}`, { method: 'DELETE' });
    assert.equal(delRes.status, 204);

    // 6. Vérification 404 après suppression
    const missingRes = await fetch(`${base}/Users/${created.id}`);
    assert.equal(missingRes.status, 404);
  } finally {
    await new Promise((resolve) => server.close(resolve));
  }
});
