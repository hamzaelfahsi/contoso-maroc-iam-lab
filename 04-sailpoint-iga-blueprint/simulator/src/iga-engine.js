/**
 * Moteur IGA pédagogique inspiré de SailPoint Identity Security Cloud (ISC).
 * Implémente : agrégation CSV RH, transforms, corrélation multi-clés,
 * détection des comptes orphelins, calcul JML, détection SoD et contrôle Leaver.
 */

export function parseCsv(csvText) {
  const lines = csvText
    .replace(/^\uFEFF/, '')
    .split(/\r?\n/)
    .filter((line) => line.trim().length > 0);

  if (lines.length === 0) return [];

  const splitRow = (line) => {
    const result = [];
    let current = '';
    let inQuotes = false;
    for (let i = 0; i < line.length; i += 1) {
      const ch = line[i];
      if (ch === '"' && line[i + 1] === '"') {
        current += '"';
        i += 1;
      } else if (ch === '"') {
        inQuotes = !inQuotes;
      } else if (ch === ',' && !inQuotes) {
        result.push(current.trim());
        current = '';
      } else {
        current += ch;
      }
    }
    result.push(current.trim());
    return result;
  };

  const headers = splitRow(lines[0]);
  return lines.slice(1).map((line) => {
    const values = splitRow(line);
    const record = {};
    headers.forEach((header, idx) => {
      record[header] = values[idx] ?? '';
    });
    return record;
  });
}

export function applyLifecycleTransform(hrStatus, transformDef) {
  const table = transformDef?.attributes?.table ?? {};
  const normalized = String(hrStatus ?? '').trim().toLowerCase();
  if (Object.hasOwn(table, normalized)) return table[normalized];
  return table.default ?? 'inactive';
}

export function applyDepartmentCodeTransform(department, transformDef) {
  const table = transformDef?.attributes?.table ?? {};
  const trimmed = String(department ?? '').trim();
  if (Object.hasOwn(table, trimmed)) return table[trimmed];
  return table.default ?? 'UNKNOWN';
}

export function normalizeEmail(email) {
  return String(email ?? '').trim().toLowerCase();
}

export function runIgaCycle({
  hrRecords,
  targetAccounts,
  roles,
  sodPolicies,
  lifecycleTransform,
  departmentTransform,
}) {
  const dataQualityIssues = [];
  const identitiesById = new Map();
  const identitiesByEmail = new Map();

  for (const hr of hrRecords) {
    const employeeId = String(hr.employeeId ?? '').trim();
    const email = normalizeEmail(hr.email);

    if (!employeeId) {
      dataQualityIssues.push({
        type: 'MISSING_EMPLOYEE_ID',
        record: hr.displayName || email || 'INCONNU',
        message: 'Identifiant RH manquant : fiche ignorée pour éviter une corrélation erronée.',
      });
      continue;
    }

    if (identitiesById.has(employeeId)) {
      dataQualityIssues.push({
        type: 'DUPLICATE_EMPLOYEE_ID',
        employeeId,
        message: `Doublon détecté sur employeeId ${employeeId}.`,
      });
      continue;
    }

    if (!hr.department || !hr.department.trim()) {
      dataQualityIssues.push({
        type: 'MISSING_DEPARTMENT',
        employeeId,
        displayName: hr.displayName,
        message: 'Département vide dans la source RH (attribution des rôles suspendue).',
      });
    }

    const identity = {
      employeeId,
      displayName: hr.displayName,
      email,
      department: hr.department,
      departmentCode: applyDepartmentCodeTransform(hr.department, departmentTransform),
      previousDepartment: hr.previousDepartment || null,
      jobTitle: hr.jobTitle,
      office: hr.office,
      lifecycleState: applyLifecycleTransform(hr.hrStatus, lifecycleTransform),
      managerId: hr.managerId || null,
      accounts: [],
      entitlements: new Set(),
      matchedRoles: [],
      correlationWarnings: [],
    };

    identitiesById.set(employeeId, identity);
    if (email) identitiesByEmail.set(email, identity);
  }

  const orphanAccounts = [];

  for (const account of targetAccounts) {
    const accEmpId = account.employeeId ? String(account.employeeId).trim() : '';
    const accEmail = normalizeEmail(account.mail || account.userPrincipalName);
    let identity = null;
    let correlationMethod = null;

    if (accEmpId && identitiesById.has(accEmpId)) {
      identity = identitiesById.get(accEmpId);
      correlationMethod = 'employeeId';
    } else if (accEmail && identitiesByEmail.has(accEmail)) {
      identity = identitiesByEmail.get(accEmail);
      correlationMethod = 'email-fallback';
      identity.correlationWarnings.push({
        source: account.source,
        accountId: account.accountId,
        message: 'Corrélé par email (employeeId manquant sur le compte cible).',
      });
    }

    if (!identity) {
      orphanAccounts.push({
        source: account.source,
        accountId: account.accountId,
        identifier: account.userPrincipalName || account.mail || account.accountId,
        entitlements: account.entitlements ?? [],
        isActive: account.accountEnabled ?? account.active ?? false,
      });
      continue;
    }

    const isActive = account.accountEnabled ?? account.active ?? false;
    identity.accounts.push({
      source: account.source,
      accountId: account.accountId,
      isActive,
      correlationMethod,
      entitlements: [...(account.entitlements ?? [])],
    });

    for (const ent of account.entitlements ?? []) {
      identity.entitlements.add(ent);
    }
  }

  const sodViolations = [];
  const activeLeaverAlerts = [];
  const jmlActions = [];
  const correlationReview = [];

  for (const identity of identitiesById.values()) {
    const held = identity.entitlements;

    for (const warning of identity.correlationWarnings) {
      correlationReview.push({
        employeeId: identity.employeeId,
        displayName: identity.displayName,
        ...warning,
      });
    }

    // 1. Calcul des rôles métier attendus
    for (const role of roles) {
      const criteria = role.membershipCriteria ?? {};
      const stateMatch = !criteria.lifecycleState || criteria.lifecycleState === identity.lifecycleState;
      const deptMatch = !criteria.department || criteria.department === identity.department;
      const titleMatch =
        !criteria.jobTitleIncludes ||
        criteria.jobTitleIncludes.some((kw) =>
          String(identity.jobTitle ?? '').toLowerCase().includes(kw.toLowerCase()),
        );

      if (stateMatch && deptMatch && titleMatch) {
        identity.matchedRoles.push(role.name);
      }
    }

    // 2. Détection des violations SoD
    for (const policy of sodPolicies) {
      const leftMatch = policy.conflictingEntitlements.left.filter((e) => held.has(e));
      const rightMatch = policy.conflictingEntitlements.right.filter((e) => held.has(e));
      if (leftMatch.length > 0 && rightMatch.length > 0) {
        sodViolations.push({
          policyId: policy.id,
          policyName: policy.name,
          severity: policy.severity,
          state: policy.state,
          employeeId: identity.employeeId,
          displayName: identity.displayName,
          leftMatched: leftMatch,
          rightMatched: rightMatch,
          remediation: policy.remediation,
        });
      }
    }

    // 3. Détection Leaver encore actif sur une source cible
    if (identity.lifecycleState === 'terminated') {
      for (const acc of identity.accounts) {
        if (acc.isActive) {
          activeLeaverAlerts.push({
            employeeId: identity.employeeId,
            displayName: identity.displayName,
            source: acc.source,
            accountId: acc.accountId,
            entitlements: acc.entitlements,
            action: 'DISABLE_AND_REVOKE_IMMEDIATELY',
          });
        }
      }
      continue;
    }

    // 4. Plan d'actions JML (Joiner / Mover)
    if (identity.lifecycleState === 'active') {
      const expectedEntitlements = new Set();
      for (const role of roles) {
        if (identity.matchedRoles.includes(role.name)) {
          for (const ent of role.expectedEntitlements ?? []) {
            expectedEntitlements.add(ent);
          }
        }
      }

      const toAdd = [...expectedEntitlements].filter((ent) => !held.has(ent));
      const obsoleteFromMove = [];

      if (identity.previousDepartment && identity.previousDepartment !== identity.department) {
        const previousDeptRoles = roles.filter(
          (r) => r.membershipCriteria?.department === identity.previousDepartment,
        );
        for (const oldRole of previousDeptRoles) {
          for (const ent of oldRole.expectedEntitlements ?? []) {
            if (held.has(ent) && !expectedEntitlements.has(ent)) {
              obsoleteFromMove.push(ent);
            }
          }
        }
        // Inclure aussi les entitlements applicatifs typiques de l'ancien département
        if (identity.previousDepartment === 'Finance') {
          for (const finEnt of ['APP-Finance-Creator', 'APP-Finance-Approver']) {
            if (held.has(finEnt) && !obsoleteFromMove.includes(finEnt)) {
              obsoleteFromMove.push(finEnt);
            }
          }
        }
      }

      if (toAdd.length > 0 || obsoleteFromMove.length > 0) {
        jmlActions.push({
          type: identity.previousDepartment ? 'MOVER' : 'JOINER_OR_DRIFT',
          employeeId: identity.employeeId,
          displayName: identity.displayName,
          fromDepartment: identity.previousDepartment,
          toDepartment: identity.department,
          remove: [...new Set(obsoleteFromMove)],
          add: toAdd,
        });
      }
    }
  }

  return {
    summary: {
      totalIdentities: identitiesById.size,
      totalAccountsEvaluated: targetAccounts.length,
      orphanCount: orphanAccounts.length,
      sodViolationCount: sodViolations.length,
      activeLeaverAlertCount: activeLeaverAlerts.length,
      correlationReviewCount: correlationReview.length,
      jmlActionCount: jmlActions.length,
      dataQualityIssueCount: dataQualityIssues.length,
    },
    identities: [...identitiesById.values()].map((id) => ({
      employeeId: id.employeeId,
      displayName: id.displayName,
      email: id.email,
      department: id.department,
      departmentCode: id.departmentCode,
      lifecycleState: id.lifecycleState,
      matchedRoles: id.matchedRoles,
      entitlements: [...id.entitlements],
      accounts: id.accounts,
    })),
    orphanAccounts,
    sodViolations,
    activeLeaverAlerts,
    correlationReview,
    jmlActions,
    dataQualityIssues,
  };
}

export function formatMarkdownReport(report) {
  const s = report.summary;
  const lines = [
    '# Rapport d’audit IGA — Contoso Maroc (Simulation)',
    '',
    '> Généré automatiquement par `04-sailpoint-iga-blueprint/simulator/src/run-demo.js`.',
    '',
    '## Synthèse',
    '',
    '| Indicateur | Valeur |',
    '|---|---|',
    `| Identités RH agrégées | ${s.totalIdentities} |`,
    `| Comptes cibles évalués | ${s.totalAccountsEvaluated} |`,
    `| Violations SoD détectées | ${s.sodViolationCount} |`,
    `| Comptes Leaver encore actifs | ${s.activeLeaverAlertCount} |`,
    `| Comptes orphelins | ${s.orphanCount} |`,
    `| Corrélations de secours (email) | ${s.correlationReviewCount} |`,
    `| Actions JML recommandées | ${s.jmlActionCount} |`,
    `| Anomalies qualité RH | ${s.dataQualityIssueCount} |`,
    '',
    '## Violations SoD',
    '',
  ];

  if (report.sodViolations.length === 0) {
    lines.push('Aucune violation SoD détectée.');
  } else {
    for (const v of report.sodViolations) {
      lines.push(
        `- **[${v.severity}] ${v.policyId}** (${v.policyName}) — ${v.displayName} (\`${v.employeeId}\`) : \`${v.leftMatched.join(', ')}\` + \`${v.rightMatched.join(', ')}\` → ${v.remediation}`,
      );
    }
  }

  lines.push('', '## Alertes Leaver (comptes encore actifs)', '');
  if (report.activeLeaverAlerts.length === 0) {
    lines.push('Aucune alerte Leaver.');
  } else {
    for (const a of report.activeLeaverAlerts) {
      lines.push(
        `- **${a.displayName}** (\`${a.employeeId}\`) encore actif sur **${a.source}** (\`${a.accountId}\`) — droits : \`${a.entitlements.join(', ')}\``,
      );
    }
  }

  lines.push('', '## Comptes orphelins', '');
  if (report.orphanAccounts.length === 0) {
    lines.push('Aucun compte orphelin.');
  } else {
    for (const o of report.orphanAccounts) {
      lines.push(
        `- **${o.source}** : \`${o.identifier}\` (actif : \`${o.isActive}\`, droits : \`${o.entitlements.join(', ')}\`)`,
      );
    }
  }

  lines.push('', '## Plan d’actions JML recommandé', '');
  if (report.jmlActions.length === 0) {
    lines.push('Aucune action JML requise.');
  } else {
    for (const j of report.jmlActions) {
      lines.push(
        `- **[${j.type}]** ${j.displayName} (\`${j.employeeId}\`) — retirer : \`${j.remove.join(', ') || 'aucun'}\` | ajouter : \`${j.add.join(', ') || 'aucun'}\``,
      );
    }
  }

  lines.push('', '## Revues corrélation & qualité de données', '');
  for (const c of report.correlationReview) {
    lines.push(`- **[CORRELATION]** ${c.displayName} (\`${c.employeeId}\`) sur ${c.source} : ${c.message}`);
  }
  for (const q of report.dataQualityIssues) {
    lines.push(`- **[QUALITE RH]** ${q.type} (${q.employeeId || q.record}) : ${q.message}`);
  }

  lines.push('');
  return lines.join('\n');
}
