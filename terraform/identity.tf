# Runtime MI — Function App uses this (Key Vault, Storage, SQL, App Config)
resource "azurerm_user_assigned_identity" "runtime" {
  name                = "mi-${local.unique}-runtime"
  location            = var.location
  resource_group_name = azurerm_resource_group.lab.name
  tags                = var.tags
}

# Deploy MI — GitHub Actions OIDC production deploy only
resource "azurerm_user_assigned_identity" "deploy" {
  name                = "mi-${local.unique}-deploy"
  location            = var.location
  resource_group_name = azurerm_resource_group.lab.name
  tags                = var.tags
}

# CI MI — GitHub PR workflows (no data-plane access in this lab)
resource "azurerm_user_assigned_identity" "ci" {
  name                = "mi-${local.unique}-ci"
  location            = var.location
  resource_group_name = azurerm_resource_group.lab.name
  tags                = var.tags
}

# Production deploy federated credential — environment-scoped subject only
resource "azurerm_federated_identity_credential" "github_prod" {
  name                = "github-prod-deploy"
  resource_group_name = azurerm_resource_group.lab.name
  parent_id           = azurerm_user_assigned_identity.deploy.id
  issuer              = "https://token.actions.githubusercontent.com"
  audience            = ["api://AzureADTokenExchange"]
  subject             = local.github_subject_prod
}

# CI federated credential — PR workflows only (no production data-plane RBAC on this MI)
resource "azurerm_federated_identity_credential" "github_ci" {
  name                = "github-ci-pr"
  resource_group_name = azurerm_resource_group.lab.name
  parent_id           = azurerm_user_assigned_identity.ci.id
  issuer              = "https://token.actions.githubusercontent.com"
  audience            = ["api://AzureADTokenExchange"]
  subject             = "repo:${var.github_org}/${var.github_repo}:pull_request"
}

# OPTIONAL / EDUCATIONAL: misconfigured PR credential — disabled by default
# Enable via terraform.tfvars simulate_misconfig = true to practice Part 3 incident
resource "azurerm_federated_identity_credential" "github_pr_misconfig" {
  count               = var.simulate_misconfig ? 1 : 0
  name                = "github-pr-misconfig-unsafe"
  resource_group_name = azurerm_resource_group.lab.name
  parent_id           = azurerm_user_assigned_identity.runtime.id
  issuer              = "https://token.actions.githubusercontent.com"
  audience            = ["api://AzureADTokenExchange"]
  subject             = "repo:${var.github_org}/${var.github_repo}:pull_request"
}
