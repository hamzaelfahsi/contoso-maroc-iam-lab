data "azuread_user" "breakglass" {
  for_each = var.enable_conditional_access ? toset(var.breakglass_user_principal_names) : toset([])

  user_principal_name = each.value
}

# CA-001 : Exiger MFA pour le groupe GG-IT sur Contoso IAM Portal
# Garanti par code : les comptes Break-Glass sont TOUJOURS dans excluded_users
resource "azuread_conditional_access_policy" "require_mfa_it" {
  count = var.enable_conditional_access ? 1 : 0

  display_name = "CA-001-Require-MFA-For-IT"
  state        = var.conditional_access_state

  conditions {
    client_app_types = ["browser", "mobileAppsAndDesktopClients"]

    applications {
      included_applications = [azuread_service_principal.contoso_iam_portal.client_id]
    }

    users {
      included_groups = [azuread_group.iam_groups["GG-IT"].object_id]
      excluded_users  = [for bg in data.azuread_user.breakglass : bg.object_id]
    }
  }

  grant_controls {
    operator          = "OR"
    built_in_controls = ["mfa"]
  }
}

# CA-002 : Bloquer l'authentification legacy (Exchange ActiveSync / autres clients)
resource "azuread_conditional_access_policy" "block_legacy_auth" {
  count = var.enable_conditional_access ? 1 : 0

  display_name = "CA-002-Block-Legacy-Authentication"
  state        = var.conditional_access_state

  conditions {
    client_app_types = ["exchangeActiveSync", "other"]

    applications {
      included_applications = ["All"]
    }

    users {
      included_users = ["All"]
      excluded_users = [for bg in data.azuread_user.breakglass : bg.object_id]
    }
  }

  grant_controls {
    operator          = "OR"
    built_in_controls = ["block"]
  }
}
