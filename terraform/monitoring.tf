resource "azurerm_log_analytics_workspace" "lab" {
  name                = local.law_name
  location            = var.location
  resource_group_name = azurerm_resource_group.lab.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = var.tags
}

resource "azurerm_log_analytics_solution" "sentinel" {
  count                 = var.enable_sentinel ? 1 : 0
  solution_name         = "SecurityInsights"
  location              = var.location
  resource_group_name   = azurerm_resource_group.lab.name
  workspace_resource_id = azurerm_log_analytics_workspace.lab.id
  workspace_name        = azurerm_log_analytics_workspace.lab.name

  plan {
    publisher = "Microsoft"
    product   = "OMSGallery/SecurityInsights"
  }

  tags = var.tags
}
