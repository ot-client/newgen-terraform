variable "repo_details" {
  description = "Map of repository names to their configuration. Supports both private and public repos."
  type = map(object({
    repository_type          = string
    image_tag_mutability     = optional(string)      # per-repo override: MUTABLE or IMMUTABLE
    encryption_type          = optional(string)      # per-repo override: AES256 or KMS
    kms_key_arn              = optional(string)      # per-repo KMS key ARN (only when encryption_type = KMS)
    tags                     = optional(map(string)) # per-repo tags
    max_untagged_image_count = optional(number)
    max_tagged_image_count   = optional(number)
    catalog_data = optional(object({
      about_text        = optional(string)
      architectures     = optional(list(string))
      description       = optional(string)
      logo_image_blob   = optional(string)
      operating_systems = optional(list(string))
      usage_text        = optional(string)
    }))
  }))
}

##################################
# IAM Access Control
##################################
variable "only_pull_accounts" {
  description = "List of AWS account IDs allowed to pull images only."
  type        = list(string)
  default     = []
}

variable "push_and_pull_accounts" {
  description = "List of AWS account IDs allowed to push and pull images."
  type        = list(string)
  default     = []
}

##################################
# Repository Default Settings
##################################
variable "image_tag_mutability" {
  description = "Default tag mutability for private repositories. Can be overridden per-repo."
  type        = string
  default     = "IMMUTABLE"

  validation {
    condition     = contains(["MUTABLE", "IMMUTABLE"], var.image_tag_mutability)
    error_message = "image_tag_mutability must be either MUTABLE or IMMUTABLE."
  }
}

variable "force_delete" {
  description = "Whether to force-delete private repositories even if they contain images."
  type        = bool
  default     = false
}

variable "scan_on_push" {
  description = "Enable image vulnerability scanning on push for private repositories."
  type        = bool
  default     = true
}

variable "encryption_type" {
  description = "Default encryption type for private repositories. Can be overridden per-repo."
  type        = string
  default     = "AES256"

  validation {
    condition     = contains(["AES256", "KMS"], var.encryption_type)
    error_message = "encryption_type must be either AES256 or KMS."
  }
}

variable "kms_key_arn" {
  description = "Default KMS key ARN. Used when encryption_type = KMS and no per-repo kms_key_arn is set."
  type        = string
  default     = null
}

variable "tag_prefix_list" {
  description = "Tag prefixes used in the lifecycle policy to identify tagged images."
  type        = list(string)
  default     = ["latest", "stable"]
}

##################################
# Replication Configuration
#
# AWS ECR replication supports (via API/Terraform):
#   - destinations       : cross-region (same account) and cross-account targets
#   - repository_filters : PREFIX_MATCH filters to scope which repos are replicated
#
# NOT supported via AWS API / Terraform provider (console-only UI features):
#   - deletion_replication : deleting from source also deletes replicated images
#   - image_backfill       : replicate existing images to new destinations
#
# Max: 10 rules, 100 destinations per rule, 100 filters per rule.
##################################
variable "replication_rules" {
  description = "List of ECR replication rules for cross-region and cross-account replication."
  type = list(object({
    destinations = list(object({
      region      = string # destination AWS region
      registry_id = string # own account ID for cross-region; target account ID for cross-account
    }))
    repository_filters = optional(list(object({
      filter      = string                    # repository name prefix, e.g. "ecrdev1111/"
      filter_type = optional(string, "PREFIX_MATCH") # only PREFIX_MATCH is supported by AWS
    })), [])
  }))
  default = []
}

##################################
# Tags
##################################
variable "tags" {
  description = "Additional tags to merge onto all resources."
  type        = map(string)
  default     = {}
}
