resource "azuread_application" "contoso_iam_portal" {
  display_name            = "Contoso IAM Portal"
  sign_in_audience        = "AzureADMyOrg"
  prevent_duplicate_names = true
  owners                  = [data.azuread_client_config.current.object_id]

  # Client SPA moderne : Authorization Code + PKCE (aucun Implicit Flow activé)
  single_page_application {
    redirect_uris = var.portal_redirect_uris
  }

  # Toutes les permissions déléguées sont déclarées explicitement (résout l'avertissement v1)
  required_resource_access {
    resource_app_id = data.azuread_service_principal.msgraph.client_id

    resource_access {
      id   = data.azuread_service_principal.msgraph.oauth2_permission_scope_ids["openid"]
      type = "Scope"
    }
    resource_access {
      id   = data.azuread_service_principal.msgraph.oauth2_permission_scope_ids["profile"]
      type = "Scope"
    }
    resource_access {
      id   = data.azuread_service_principal.msgraph.oauth2_permission_scope_ids["email"]
      type = "Scope"
    }
    resource_access {
      id   = data.azuread_service_principal.msgraph.oauth2_permission_scope_ids["User.Read"]
      type = "Scope"
    }
  }
}

resource "azuread_service_principal" "contoso_iam_portal" {
  client_id                    = azuread_application.contoso_iam_portal.client_id
  app_role_assignment_required = true
  owners                       = [data.azuread_client_config.current.object_id]
}

# Assignation explicite par groupe (moindre privilège applicatif : IT uniquement)
resource "azuread_app_role_assignment" "gg_it_portal_access" {
  app_role_id         = "00000000-0000-0000-0000-000000000000"
  principal_object_id = azuread_group.iam_groups["GG-IT"].object_id
  resource_object_id  = azuread_service_principal.contoso_iam_portal.object_id
}
