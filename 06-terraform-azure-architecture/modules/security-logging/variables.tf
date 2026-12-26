variable "name_prefix" {
  type = string
}

variable "unique_suffix" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "tenant_id" {
  type = string
}

variable "log_retention_days" {
  type = number
}

variable "enable_entra_diagnostic_settings" {
  type = bool
}

variable "tags" {
  type = map(string)
}
