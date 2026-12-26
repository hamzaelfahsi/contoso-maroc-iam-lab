resource "random_password" "initial_passwords" {
  for_each = local.users

  length           = 20
  special          = true
  override_special = "!@#%&*-_=+?"
  min_upper        = 2
  min_lower        = 2
  min_numeric      = 2
  min_special      = 2
}

resource "azuread_user" "employees" {
  for_each = local.users

  user_principal_name   = "${each.value.mail_nickname}@${var.tenant_domain}"
  display_name          = each.value.display_name
  mail_nickname         = each.value.mail_nickname
  employee_id           = each.value.employee_id
  department            = each.value.department
  job_title             = each.value.job_title
  office_location       = each.value.office_location
  company_name          = "Contoso Maroc"
  usage_location        = "MA"
  account_enabled       = true
  password              = random_password.initial_passwords[each.key].result
  force_password_change = true

  lifecycle {
    ignore_changes = [
      password,
      force_password_change,
    ]
  }
}
