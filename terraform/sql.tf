resource "azurerm_mssql_server" "lab" {
  name                         = local.sql_name
  resource_group_name          = azurerm_resource_group.lab.name
  location                     = var.location
  version                      = "12.0"
  administrator_login          = var.sql_admin_login
  administrator_login_password = var.sql_admin_password
  minimum_tls_version          = "1.2"
  tags                         = var.tags

  azuread_administrator {
    login_username = "AzureADAdmin"
    object_id      = data.azurerm_client_config.current.object_id
    tenant_id      = data.azurerm_client_config.current.tenant_id
  }
}

resource "azurerm_mssql_database" "lab" {
  name           = "PatientDB"
  server_id      = azurerm_mssql_server.lab.id
  sku_name       = "Basic"
  max_size_gb    = 2
  zone_redundant = false
}

resource "azurerm_mssql_firewall_rule" "allow_azure" {
  name             = "AllowAzureServices"
  server_id        = azurerm_mssql_server.lab.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "0.0.0.0"
}

resource "azurerm_role_assignment" "sql_runtime_db_contributor" {
  scope                = azurerm_mssql_database.lab.id
  role_definition_name = "SQL DB Contributor"
  principal_id         = azurerm_user_assigned_identity.runtime.principal_id
}
