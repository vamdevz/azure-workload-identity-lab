resource "azurerm_servicebus_namespace" "lab" {
  name                = "sb-${local.unique}"
  location            = var.location
  resource_group_name = azurerm_resource_group.lab.name
  sku                 = "Basic"
  tags                = var.tags
}

resource "azurerm_servicebus_queue" "patient_events" {
  name         = "patient-events"
  namespace_id = azurerm_servicebus_namespace.lab.id
}

resource "azurerm_role_assignment" "servicebus_runtime_sender" {
  scope                = azurerm_servicebus_namespace.lab.id
  role_definition_name = "Azure Service Bus Data Sender"
  principal_id         = azurerm_user_assigned_identity.runtime.principal_id
}
