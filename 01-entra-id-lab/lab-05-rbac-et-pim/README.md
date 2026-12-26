# LAB 05 — RBAC, privilèges excessifs et PIM

## Objectif

Appliquer le **moindre privilège** avec les rôles intégrés Entra ID, simuler et corriger une dérive de privilèges, puis convertir les rôles administratifs permanents en **rôles éligibles Just-in-Time (JIT)** via **Microsoft Entra PIM** (essai P2).

## Étapes

### Partie A — RBAC (Free)
1. Attribuer les rôles selon [../../docs/matrice-rbac-sod.md](../../docs/matrice-rbac-sod.md) (ou via `02-terraform-entra-iac/roles.tf`) :
   - `Sara El Amrani` → `User Administrator`
   - `Yassine Alaoui` → `Helpdesk Administrator`
   - `Omar Mansouri` → `Global Reader`
   - `Ahmed Bennani` → **Aucun rôle**
2. **Scénario de privilège excessif** : attribuer temporairement `Global Administrator` à `Ahmed Bennani`, constater l'écart avec la matrice RBAC, puis **retirer** le rôle immédiatement et vérifier l'entrée correspondante dans *Audit Logs*.

### Partie B — Durcissement avec PIM (essai Entra ID P2)
1. Convertir `Sara`, `Yassine` et `Omar` d'**Active (permanent)** vers **Eligible** (*PIM → Microsoft Entra roles → Assignments*).
2. Configurer les paramètres d'activation :
   - Durée maximale : **4 h** (`User Administrator`, `Helpdesk Administrator`), **8 h** (`Global Reader`).
   - **Exiger une justification métier** et un numéro de ticket.
   - **Exiger MFA** à l'activation.
3. Tester une activation par `Sara`, vérifier la trace d'activation dans *PIM → Audit history* puis désactiver/laisser expirer.
4. *(Note)* : les comptes **`LAB-BREAKGLASS-01` / `02`** restent **permanents** hors PIM pour ne jamais dépendre de PIM en situation de crise.

## Captures réalisées (`screenshots/`)

### 1. Attributions PIM *Eligible* (`Sara`, `Yassine`, `Omar`)
![Attributions éligibles PIM](screenshots/01-pim-eligible.png)

### 2. Activation JIT avec justification (`Ticket IAM-101`)
![Activation PIM avec justification](screenshots/02-pim-activation.png)

### 3. Vérification post-PIM par audit PowerShell (`3` rôles actifs restants contre `5` avant PIM)
![Audit des rôles actifs après bascule PIM](../../05-automation-scripts/screenshots/05-ca-backup-and-mfa-audit.png)
