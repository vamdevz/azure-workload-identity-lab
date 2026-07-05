output "resource_group_name" {
  value = azurerm_resource_group.lab.name
}

output "subscription_id" {
  value = var.subscription_id
}

output "tenant_id" {
  value = var.tenant_id
}

output "log_analytics_workspace_id" {
  value = azurerm_log_analytics_workspace.lab.id
}

output "sentinel_enabled" {
  value = var.enable_sentinel
}

output "runtime_managed_identity" {
  description = "Function App runtime identity — Key Vault, Storage, SQL, App Config, Service Bus"
  value = {
    name       = azurerm_user_assigned_identity.runtime.name
    client_id  = azurerm_user_assigned_identity.runtime.client_id
    principal_id = azurerm_user_assigned_identity.runtime.principal_id
  }
}

output "deploy_managed_identity" {
  description = "GitHub Actions production deploy identity"
  value = {
    name       = azurerm_user_assigned_identity.deploy.name
    client_id  = azurerm_user_assigned_identity.deploy.client_id
    principal_id = azurerm_user_assigned_identity.deploy.principal_id
  }
}

output "ci_managed_identity" {
  description = "GitHub Actions CI / PR identity (no data-plane RBAC in lab)"
  value = {
    name       = azurerm_user_assigned_identity.ci.name
    client_id  = azurerm_user_assigned_identity.ci.client_id
    principal_id = azurerm_user_assigned_identity.ci.principal_id
  }
}

output "github_federated_subject_prod" {
  value = local.github_subject_prod
}

output "key_vault_name" {
  value = azurerm_key_vault.lab.name
}

output "storage_account_name" {
  value = azurerm_storage_account.lab.name
}

output "function_app_name" {
  value = azurerm_linux_function_app.lab.name
}

output "function_app_default_hostname" {
  value = azurerm_linux_function_app.lab.default_hostname
}

output "sql_server_fqdn" {
  value = azurerm_mssql_server.lab.fully_qualified_domain_name
}

output "app_configuration_endpoint" {
  value = azurerm_app_configuration.lab.endpoint
}

output "servicebus_namespace" {
  value = azurerm_servicebus_namespace.lab.name
}

output "github_secrets_to_configure" {
  description = "Add these as GitHub repository secrets after first terraform apply"
  value = {
    AZURE_CLIENT_ID       = azurerm_user_assigned_identity.deploy.client_id
    AZURE_TENANT_ID       = var.tenant_id
    AZURE_SUBSCRIPTION_ID = var.subscription_id
    AZURE_CI_CLIENT_ID    = azurerm_user_assigned_identity.ci.client_id
  }
  sensitive = false
}
