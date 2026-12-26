# LAB 07 — Réinitialisation de mot de passe en libre-service (SSPR)

## Objectif

Déployer **SSPR** de façon ciblée pour réduire la charge du Helpdesk tout en garantissant un niveau élevé de vérification d'identité et une traçabilité complète dans les *Audit Logs*.

## Configuration recommandée

- **Périmètre** : `Selected` → groupe **`GG-IT`** (déploiement progressif par pilote plutôt que `All` directement).
- **Nombre de méthodes requises pour réinitialiser** : **2** (meilleur équilibre sécurité / UX pour une population technique).
- **Méthodes autorisées** : Microsoft Authenticator (notification/code), Email secondaire (sans SMS si possible).
- **Notifications** : activer la notification utilisateur à chaque réinitialisation + notification admin lorsqu'un autre administrateur réinitialise son mot de passe.
- **Note sécurité** : l'**enregistrement combiné** (*Combined security information registration*) est désormais la norme dans Entra ID (un seul portail `aka.ms/mysecurityinfo` pour MFA + SSPR).

## Étapes

1. Activer SSPR sur **`GG-IT`** (*Entra ID → Protection → Password reset → Properties*).
2. Configurer les méthodes et notifications ci-dessus.
3. Tester une réinitialisation complète avec `Ahmed Bennani` sur `https://passwordreset.microsoftonline.com` (navigation privée).
4. Se reconnecter avec le nouveau mot de passe pour confirmer la validité.
5. Vérifier les événements `Reset password (self-service)` et `Self-service password reset flow activity progress` dans *Audit Logs*.

## Retour d'expérience / Points de vigilance

- **MFA vs SSPR** : le MFA renforce la **connexion** ; le SSPR permet la **récupération** d'un mot de passe oublié. Les deux sont complémentaires et doivent utiliser des méthodes résistantes au phishing autant que possible.
- Les administrateurs sont toujours soumis à SSPR avec **2 méthodes obligatoires** (et non désactivables via le paramètre standard *End users*).

## Captures réalisées (`screenshots/`)

### 1. Périmètre SSPR ciblé sur `GG-IT`
![SSPR ciblé sur GG-IT](screenshots/01-sspr-properties-gg-it.png)

### 2. Exigence de 2 méthodes d'authentification
![Méthodes requises SSPR](screenshots/02-sspr-methods.png)

### 3. Réinitialisation réussie par l'utilisateur test
![Réinitialisation SSPR réussie](screenshots/03-sspr-success.png)

### 4. Traçabilité dans les *Audit Logs*
![Audit Logs SSPR](screenshots/04-sspr-audit-log.png)
