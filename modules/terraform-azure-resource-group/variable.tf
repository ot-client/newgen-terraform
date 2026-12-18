variable "resource_group_name" {
  description = "Name of the Azure resource group"
  type        = string
}

variable "location" {
  description = "Azure region where the resource group will be created"
  type        = string
}

variable "tags" {
  description = "Tags to apply to the resource group"
  type        = map(string)
  default     = {}
}

variable "enable_delete_lock" {
  description = "Whether to enable a CanNotDelete management lock on the resource group."
  type        = bool
  default     = false
}

variable "lock_name" {
  description = "Name of the management lock."
  type        = string
  default     = "resource-group-delete-lock"
}
