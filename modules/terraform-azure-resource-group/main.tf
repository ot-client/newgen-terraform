resource "azurerm_resource_group" "this" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_management_lock" "delete_lock" {
  count      = var.enable_delete_lock ? 1 : 0
  name       = var.lock_name
  scope      = azurerm_resource_group.this.id
  lock_level = "CanNotDelete"
  notes      = "Protect resource group from accidental deletion"
}
