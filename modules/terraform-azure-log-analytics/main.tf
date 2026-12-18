resource "azurerm_log_analytics_workspace" "log_analytics" {
  name                = var.workspace_name
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = var.sku
  retention_in_days   = var.retention_in_days

  tags = var.tags
}

resource "azurerm_management_lock" "delete_lock" {
  count      = var.enable_delete_lock ? 1 : 0
  name       = var.lock_name
  scope      = azurerm_log_analytics_workspace.log_analytics.id
  lock_level = "CanNotDelete"
  notes      = "Protect Log Analytics Workspace from accidental deletion"
}
