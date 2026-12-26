locals {
  users = {
    ahmed = {
      employee_id     = "CM-1001"
      display_name    = "Ahmed Bennani"
      mail_nickname   = "ahmed.bennani"
      department      = "Informatique"
      job_title       = "Analyste Support Cloud"
      office_location = "Rabat"
      groups          = ["GG-IT", "APP-Cloud-Admins"]
    }
    sara = {
      employee_id     = "CM-1002"
      display_name    = "Sara El Amrani"
      mail_nickname   = "sara.elamrani"
      department      = "Informatique"
      job_title       = "Analyste IAM"
      office_location = "Rabat"
      groups          = ["GG-IT", "GG-IT-IAM", "APP-Cloud-Admins"]
    }
    yassine = {
      employee_id     = "CM-1003"
      display_name    = "Yassine Alaoui"
      mail_nickname   = "yassine.alaoui"
      department      = "Informatique"
      job_title       = "Technicien Helpdesk"
      office_location = "Casablanca"
      groups          = ["GG-IT", "GG-Helpdesk", "APP-Helpdesk"]
    }
    nadia = {
      employee_id     = "CM-1004"
      display_name    = "Nadia Idrissi"
      mail_nickname   = "nadia.idrissi"
      department      = "Ressources Humaines"
      job_title       = "Spécialiste RH"
      office_location = "Rabat"
      groups          = ["GG-HR", "APP-HR"]
    }
    imane = {
      employee_id     = "CM-1005"
      display_name    = "Imane Tazi"
      mail_nickname   = "imane.tazi"
      department      = "Ressources Humaines"
      job_title       = "Assistante RH"
      office_location = "Casablanca"
      groups          = ["GG-HR", "APP-HR"]
    }
    karim = {
      employee_id     = "CM-1006"
      display_name    = "Karim Bennani"
      mail_nickname   = "karim.bennani"
      department      = "Finance"
      job_title       = "Analyste Financier"
      office_location = "Rabat"
      groups          = ["GG-Finance", "APP-Finance-Creator"]
    }
    salma = {
      employee_id     = "CM-1007"
      display_name    = "Salma Naciri"
      mail_nickname   = "salma.naciri"
      department      = "Finance"
      job_title       = "Assistante Finance"
      office_location = "Casablanca"
      groups          = ["GG-Finance", "APP-Finance-Approver"]
    }
    omar = {
      employee_id     = "CM-1008"
      display_name    = "Omar Mansouri"
      mail_nickname   = "omar.mansouri"
      department      = "Management"
      job_title       = "Responsable Informatique"
      office_location = "Rabat"
      groups          = ["GG-Management", "GG-IT"]
    }
  }

  groups = {
    "GG-IT"                = "Groupe organisationnel — Département Informatique"
    "GG-IT-IAM"            = "Groupe organisationnel — Équipe Ingénierie IAM"
    "GG-Helpdesk"          = "Groupe organisationnel — Support Helpdesk"
    "GG-HR"                = "Groupe organisationnel — Ressources Humaines"
    "GG-Finance"           = "Groupe organisationnel — Finance et Comptabilité"
    "GG-Management"        = "Groupe organisationnel — Direction IT et Managers"
    "APP-Cloud-Admins"     = "Accès applicatif — Administration cloud et portails techniques"
    "APP-Helpdesk"         = "Accès applicatif — Outil ITSM et support standard"
    "APP-Finance-Creator"  = "Accès applicatif — Création fournisseurs ERP Finance [SoD: Critique avec APP-Finance-Approver]"
    "APP-Finance-Approver" = "Accès applicatif — Approbation paiements ERP Finance [SoD: Critique avec APP-Finance-Creator]"
    "APP-HR"               = "Accès applicatif — Portail RH"
  }

  group_memberships = merge([
    for user_key, user in local.users : {
      for group_name in user.groups : "${user_key}-${group_name}" => {
        user_key   = user_key
        group_name = group_name
      }
    }
  ]...)
}
