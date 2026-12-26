resource "azuread_directory_role" "user_administrator" {
  display_name = "User Administrator"
}

resource "azuread_directory_role" "helpdesk_administrator" {
  display_name = "Helpdesk Administrator"
}

resource "azuread_directory_role" "global_reader" {
  display_name = "Global Reader"
}

resource "azuread_directory_role_assignment" "sara_user_admin" {
  count = var.manage_directory_roles ? 1 : 0

  role_id             = azuread_directory_role.user_administrator.template_id
  principal_object_id = azuread_user.employees["sara"].object_id
}

resource "azuread_directory_role_assignment" "yassine_helpdesk_admin" {
  count = var.manage_directory_roles ? 1 : 0

  role_id             = azuread_directory_role.helpdesk_administrator.template_id
  principal_object_id = azuread_user.employees["yassine"].object_id
}

resource "azuread_directory_role_assignment" "omar_global_reader" {
  count = var.manage_directory_roles ? 1 : 0

  role_id             = azuread_directory_role.global_reader.template_id
  principal_object_id = azuread_user.employees["omar"].object_id
}
