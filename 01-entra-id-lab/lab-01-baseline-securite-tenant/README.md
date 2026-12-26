# LAB 01 — Baseline sécurité du tenant & comptes Break-Glass

## Objectif

Configurer un tenant **Microsoft Entra ID** propre et résilient pour **Contoso Maroc**, avec des comptes d'urgence conformes aux recommandations Microsoft et une élévation Azure désactivée par défaut.

## Environnement requis

- Microsoft Entra ID Free (essai P1/P2 activé ultérieurement au LAB-05 / LAB-09)
- Domaine initial de test `<TENANT_DOMAIN>.onmicrosoft.com`

## Architecture de base

```mermaid
flowchart TD
    T["Tenant Entra ID (Contoso Maroc)"] --> SD["Security Defaults : Activés (phase initiale)"]
    T --> ADM["Admin quotidien (sans Global Admin permanent si PIM actif)"]
    T --> BG1["LAB-BREAKGLASS-01 (Global Admin permanent, exclu CA)"]
    T --> BG2["LAB-BREAKGLASS-02 (Recommandé — secours secondaire)"]
    T --> AZ["Access management for Azure resources : NON"]
```

## Étapes

1. **Vérifier le domaine principal** : *Entra ID → Domain names* → confirmer `<TENANT_DOMAIN>.onmicrosoft.com`.
2. **Durcir les propriétés du tenant** : *Entra ID → Overview → Properties* :
   - Définir un contact technique générique de lab (pas une adresse personnelle exposée).
   - Vérifier que **Access management for Azure resources** est positionné sur **`No`** (ne l'activer que ponctuellement en cas de récupération RBAC Azure).
3. **Créer les comptes Break-Glass** (*cloud-only*) :
   - `LAB-BREAKGLASS-01@<TENANT_DOMAIN>.onmicrosoft.com` (nom explicite — corrige la v1).
   - `LAB-BREAKGLASS-02@<TENANT_DOMAIN>.onmicrosoft.com` (recommandé en production).
   - Mot de passe très long (> 20 caractères aléatoires) stocké hors ligne dans un coffre-fort, sans numéro de téléphone personnel.
   - Attribuer `Global Administrator` en direct (jamais via PIM pour éviter de dépendre du service PIM en cas de panne).
4. **Activer Security Defaults** pour la phase initiale (sera **désactivé avant d'activer Conditional Access** au LAB-09).
5. **Contrôler les Sign-in Logs** initiaux et préparer une alerte si un compte Break-Glass se connecte (en prod via Log Analytics / Sentinel).

## Critères de validation

- [x] Domaine principal vérifié
- [x] `Access management for Azure resources` = **`No`**
- [x] `LAB-BREAKGLASS-01` créé et membre de `Global Administrator`
- [x] Security Defaults actif (phase initiale)
- [x] Connexions visibles dans *Sign-in Logs*

## Retour d'expérience / Points de vigilance

- **Ne jamais nommer un compte d'urgence `contoso lab` ou avec un prénom réel** : son rôle doit être évident dans les logs d'audit pour déclencher immédiatement une revue en cas de connexion.
- Garder *Access management for Azure resources* à `No` évite qu'un Global Admin dispose en permanence du rôle `User Access Administrator` sur tous les abonnements Azure.

## Captures réalisées (`screenshots/`)

### Domaine principal du locataire
![Domaine principal](screenshots/01-domain-overview.png)

### Compte d'urgence `LAB-BREAKGLASS-01`
![Break-Glass User](screenshots/02-breakglass-users.png)

### Durcissement du tenant (`Access management = No`, `Security defaults = Enabled`)
![Propriétés durcies du tenant](screenshots/03-tenant-properties-hardened.png)
