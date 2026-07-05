data "azurerm_client_config" "current" {}

resource "azurerm_role_assignment" "terraform_kv_admin" {
  scope                = azurerm_key_vault.lab.id
  role_definition_name = "Key Vault Administrator"
  principal_id         = data.azurerm_client_config.current.object_id
}

resource "azurerm_key_vault" "lab" {
  name                       = local.kv_name
  location                   = var.location
  resource_group_name        = azurerm_resource_group.lab.name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  soft_delete_retention_days = 7
  purge_protection_enabled   = false
  rbac_authorization_enabled = true
  tags                       = var.tags
}

resource "azurerm_role_assignment" "kv_runtime_secrets_user" {
  scope                = azurerm_key_vault.lab.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.runtime.principal_id
}

resource "azurerm_role_assignment" "kv_deploy_secrets_officer" {
  scope                = azurerm_key_vault.lab.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = azurerm_user_assigned_identity.deploy.principal_id
}

# Demo secrets (rotated in incident simulation exercises)
resource "azurerm_key_vault_secret" "demo_db_connection" {
  name         = "DemoDbConnectionString"
  value        = "Server=${azurerm_mssql_server.lab.fully_qualified_domain_name};Database=${azurerm_mssql_database.lab.name};"
  key_vault_id = azurerm_key_vault.lab.id

  depends_on = [azurerm_role_assignment.kv_deploy_secrets_officer]
}

resource "azurerm_key_vault_secret" "demo_api_key" {
  name         = "DemoApiKey"
  value        = random_string.suffix.result
  key_vault_id = azurerm_key_vault.lab.id

  depends_on = [azurerm_role_assignment.kv_deploy_secrets_officer]
}
