# Installation des outils sur Windows (PowerShell)

Sur un poste Windows vierge (ici `git` et `node` sont déjà présents), voici les commandes officielles `winget` pour activer **tout** le laboratoire en local.

## 1. Terraform CLI

```powershell
winget install --id HashiCorp.Terraform -e
terraform -version
```

## 2. Azure CLI

```powershell
winget install --id Microsoft.AzureCLI -e
az version
```

## 3. PowerShell 7 & SDK Microsoft Graph

```powershell
winget install --id Microsoft.PowerShell -e
# Ouvrir ensuite PowerShell 7 (pwsh) puis :
Install-Module Microsoft.Graph -Scope CurrentUser -Force
Get-InstalledModule Microsoft.Graph
```

## 4. Docker Desktop (pour ForgeRock / Open Identity Platform)

```powershell
winget install --id Docker.DockerDesktop -e
# Redémarrer si demandé, lancer Docker Desktop puis vérifier :
docker --version
docker compose version
```

> **Astuce matérielle** : prévoir au moins **8 Go de RAM libres** (WSL 2 activé) pour exécuter confortablement OpenDJ + OpenAM ensemble.

## 5. Vérification globale

```powershell
foreach ($cmd in @('git', 'node', 'terraform', 'az', 'pwsh', 'docker')) {
    $p = Get-Command $cmd -ErrorAction SilentlyContinue
    if ($p) { "[OK] $cmd -> $($p.Source)" } else { "[MANQUANT] $cmd" }
}
```
