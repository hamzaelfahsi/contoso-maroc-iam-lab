output "managed_user_upns" {
  description = "Liste des UPN créés pour Contoso Maroc."
  value       = { for k, u in azuread_user.employees : k => u.user_principal_name }
}

output "group_object_ids" {
  description = "Identifiants des groupes organisationnels et applicatifs."
  value       = { for k, g in azuread_group.iam_groups : k => g.object_id }
}

output "contoso_iam_portal_client_id" {
  description = "Client ID de l'application Contoso IAM Portal (non secret)."
  value       = azuread_application.contoso_iam_portal.client_id
}

output "contoso_iam_portal_sp_object_id" {
  description = "Object ID du Service Principal de Contoso IAM Portal."
  value       = azuread_service_principal.contoso_iam_portal.object_id
}

output "conditional_access_enabled" {
  description = "Indique si les politiques Conditional Access ont été déployées."
  value       = var.enable_conditional_access
}
