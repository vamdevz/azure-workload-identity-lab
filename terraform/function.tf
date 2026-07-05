resource "azurerm_service_plan" "lab" {
  name                = local.plan_name
  location            = var.location
  resource_group_name = azurerm_resource_group.lab.name
  os_type             = "Linux"
  sku_name            = "Y1"
  tags                = var.tags
}

data "archive_file" "function" {
  type        = "zip"
  source_dir  = "${path.module}/../function"
  output_path = "${path.module}/../function.zip"
}

resource "azurerm_linux_function_app" "lab" {
  name                = local.func_name
  location            = var.location
  resource_group_name = azurerm_resource_group.lab.name
  service_plan_id     = azurerm_service_plan.lab.id

  storage_account_name       = azurerm_storage_account.lab.name
  storage_account_access_key = azurerm_storage_account.lab.primary_access_key

  functions_extension_version = "~4"

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.runtime.id]
  }

  site_config {
    application_stack {
      python_version = "3.11"
    }
  }

  app_settings = {
    AZURE_CLIENT_ID            = azurerm_user_assigned_identity.runtime.client_id
    SQL_SERVER                 = azurerm_mssql_server.lab.fully_qualified_domain_name
    SQL_DATABASE               = azurerm_mssql_database.lab.name
    STORAGE_ACCOUNT_URL        = azurerm_storage_account.lab.primary_blob_endpoint
    SERVICEBUS_NAMESPACE       = "${azurerm_servicebus_namespace.lab.name}.servicebus.windows.net"
    APPCONFIG_ENDPOINT         = azurerm_app_configuration.lab.endpoint
    AzureWebJobsStorage        = azurerm_storage_account.lab.primary_connection_string
    FUNCTIONS_WORKER_RUNTIME   = "python"
  }

  zip_deploy_file = data.archive_file.function.output_path

  tags = var.tags

  depends_on = [
    azurerm_role_assignment.kv_runtime_secrets_user,
    azurerm_role_assignment.storage_runtime_blob_contributor,
    azurerm_role_assignment.appconfig_runtime_reader,
    azurerm_role_assignment.servicebus_runtime_sender,
  ]
}
