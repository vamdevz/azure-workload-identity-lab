resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

locals {
  unique   = "${var.prefix}${random_string.suffix.result}"
  rg_name  = "rg-${local.unique}-lab"
  kv_name  = "kv-${local.unique}"
  st_name  = "st${local.unique}"
  sql_name = "sql-${local.unique}"
  ac_name  = "appcs-${local.unique}"
  law_name = "law-${local.unique}"
  plan_name = "asp-${local.unique}"
  func_name = "func-${local.unique}-processor"

  github_subject_prod = "repo:${var.github_org}/${var.github_repo}:environment:${var.github_environment}"
}

resource "azurerm_resource_group" "lab" {
  name     = local.rg_name
  location = var.location
  tags     = var.tags
}
