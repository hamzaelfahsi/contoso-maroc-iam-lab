# Matrice d'identités, groupes, RBAC et SoD — Contoso Maroc

> Toutes les identités ci-dessous sont **fictives** et servent de jeu de données commun entre Entra ID, Terraform, OpenDJ (LDIF), le blueprint SailPoint ISC et les scripts PowerShell.

## 1. Utilisateurs (source RH autoritative)

| `employeeId` | Nom affiché | UPN cible | Département | Poste | Bureau | Statut initial |
|---|---|---|---|---|---|---|
| `CM-1001` | Ahmed Bennani | `ahmed.bennani@<DOMAIN>` | Informatique | Analyste Support Cloud | Rabat | `active` |
| `CM-1002` | Sara El Amrani | `sara.elamrani@<DOMAIN>` | Informatique | Analyste IAM | Rabat | `active` |
| `CM-1003` | Yassine Alaoui | `yassine.alaoui@<DOMAIN>` | Informatique | Technicien Helpdesk | Casablanca | `active` |
| `CM-1004` | Nadia Idrissi | `nadia.idrissi@<DOMAIN>` | Ressources Humaines | Spécialiste RH | Rabat | `active` |
| `CM-1005` | Imane Tazi | `imane.tazi@<DOMAIN>` | Ressources Humaines | Assistante RH | Casablanca | `active` |
| `CM-1006` | Karim Bennani | `karim.bennani@<DOMAIN>` | Finance | Analyste Financier | Rabat | `active` |
| `CM-1007` | Salma Naciri | `salma.naciri@<DOMAIN>` | Finance | Assistante Finance | Casablanca | `active` |
| `CM-1008` | Omar Mansouri | `omar.mansouri@<DOMAIN>` | Management | Responsable Informatique | Rabat | `active` |
| `CM-1009` | Jean Dupont | `jean.dupont@<DOMAIN>` | Finance → Informatique | Scénario JML complet | Rabat | `joiner` |

## 2. Comptes d'urgence (Break-Glass)

Microsoft recommande **deux comptes cloud-only dédiés** avec des noms explicites et sans dépendance à un téléphone personnel.

| Compte | Rôle | MFA | Conditional Access | Surveillance |
|---|---|---|---|---|
| `LAB-BREAKGLASS-01` | `Global Administrator` (permanent) | Clé FIDO2 / méthode résistante au phishing stockée hors ligne | **Exclu explicitement** de toutes les policies CA | Alerte immédiate sur toute connexion |
| `LAB-BREAKGLASS-02` | `Global Administrator` (permanent, optionnel en lab) | Clé FIDO2 secondaire | **Exclu explicitement** de toutes les policies CA | Test d'accès trimestriel documenté |

> **Rappel critique** : en V1, `LAB-BREAKGLASS-01` figurait par erreur sous **`Include`** dans `CA-001`. Dans cette v2, il est **exclusivement sous `Exclude`** (portail et Terraform).

---

## 3. Architecture des groupes

### Groupes organisationnels (`GG-*`)
- `GG-IT` — Ensemble du département Informatique
- `GG-IT-IAM` — Équipe ingénierie IAM
- `GG-Helpdesk` — Support niveau 1 / Helpdesk
- `GG-HR` — Ressources Humaines
- `GG-Finance` — Finance & Comptabilité
- `GG-Management` — Direction IT & managers

### Groupes d'accès applicatifs (`APP-*`)
- `APP-Cloud-Admins` — Administration cloud / portails techniques
- `APP-Helpdesk` — Outil ITSM & réinitialisation standard
- `APP-Finance-Creator` — Création fournisseurs / saisie ERP Finance *(sensible SoD)*
- `APP-Finance-Approver` — Approbation paiements ERP Finance *(sensible SoD)*
- `APP-HR` — Portail RH

---

## 4. Matrice RBAC & PIM (Microsoft Entra ID)

| Utilisateur | Rôle Entra ID | Mode cible | Justification métier |
|---|---|---|---|
| Sara El Amrani | `User Administrator` | **Eligible (PIM)**, 4 h max, justification | Administration IAM des comptes et groupes |
| Yassine Alaoui | `Helpdesk Administrator` | **Eligible (PIM)**, 4 h max, justification | Support utilisateurs et reset mot de passe non-admins |
| Omar Mansouri | `Global Reader` | **Eligible (PIM)**, 8 h max | Visibilité lecture seule pour supervision |
| Ahmed Bennani | Aucun | Standard | Support cloud sans privilège d'annuaire |
| Karim / Salma / Nadia / Imane | Aucun | Standard | Métiers Finance / RH (droits via groupes `APP-*`) |

---

## 5. Règles de séparation des tâches (SoD)

| ID | Nom de la règle | Entitlements incompatibles | Sévérité | Action attendue |
|---|---|---|---|---|
| `SOD-001` | Finance — Création vs Approbation paiement | `APP-Finance-Creator` **+** `APP-Finance-Approver` | **Critique** | Blocage ou révocation immédiate + alerte manager |
| `SOD-002` | IAM — Admin utilisateurs vs Finance Approver | `Role:User-Administrator` **+** `APP-Finance-Approver` | **Élevée** | Revue conformité obligatoire / exception limitée dans le temps |
| `SOD-003` | Support — Helpdesk Admin vs Admin Cloud | `Role:Helpdesk-Administrator` **+** `APP-Cloud-Admins` | **Moyenne** | Justification métier et certification trimestrielle |
