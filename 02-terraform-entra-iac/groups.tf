resource "azuread_group" "iam_groups" {
  for_each = local.groups

  display_name            = each.key
  description             = each.value
  security_enabled        = true
  mail_enabled            = false
  prevent_duplicate_names = true
  owners                  = [data.azuread_client_config.current.object_id]
}

resource "azuread_group_member" "memberships" {
  for_each = local.group_memberships

  group_object_id  = azuread_group.iam_groups[each.value.group_name].object_id
  member_object_id = azuread_user.employees[each.value.user_key].object_id
}
