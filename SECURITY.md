# Politique de sécurité du laboratoire

Ce dépôt est un **laboratoire pédagogique IAM** basé sur l'organisation fictive **Contoso Maroc**.

## Garanties de confidentialité

- **Aucun secret réel** (mot de passe, `client_secret`, certificat privé, refresh token, clé API, `.tfstate`, `.tfvars` réel ou `.env`) ne doit être versionné.
- Les identifiants de locataire/abonnement utilisent exclusivement des placeholders (`<TENANT_ID>`, `<SUBSCRIPTION_ID>`, `<CLIENT_ID>`).
- Les captures d'écran publiées dans `screenshots/` doivent être vérifiées et anonymisées conformément à [docs/guide-captures-anonymisees.md](docs/guide-captures-anonymisees.md) (aucune adresse IP publique, aucun Tenant ID, aucun email personnel, aucun overlay système).
- Les services locaux Docker (`OpenDJ`, `OpenAM`) et le serveur mock `SCIM 2.0` écoutent exclusivement sur **`127.0.0.1`**.

## Protection des comptes à privilèges

- Les comptes `LAB-BREAKGLASS-01` (et `02`) sont **exclusivement placés sous `Exclude`** dans toutes les politiques Conditional Access (contrôle imposé aussi par validation Terraform dans `02-terraform-entra-iac/variables.tf`).
- Les scripts destructifs ou de modification (`05-automation-scripts/`) supportent `-WhatIf` et refusent de désactiver un compte `lab-breakglass-*`.

## Signalement

Si vous repérez par inadvertance un identifiant sensible ou une mauvaise pratique de sécurité dans ce dépôt, ouvrez une *Issue* GitHub sans exposer la valeur concernée.
