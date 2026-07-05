resource "azurerm_app_configuration" "lab" {
  name                = local.ac_name
  resource_group_name = azurerm_resource_group.lab.name
  location            = var.location
  sku                 = "free"
  tags                = var.tags
}

resource "azurerm_app_configuration_key" "max_records" {
  configuration_store_id = azurerm_app_configuration.lab.id
  key                    = "PatientQuery:MaxRecords"
  label                  = "production"
  value                  = "10"
}

resource "azurerm_role_assignment" "appconfig_runtime_reader" {
  scope                = azurerm_app_configuration.lab.id
  role_definition_name = "App Configuration Data Reader"
  principal_id         = azurerm_user_assigned_identity.runtime.principal_id
}
