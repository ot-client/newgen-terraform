data "aws_caller_identity" "current" {}

locals {
  current_account        = format("arn:aws:iam::%s:root", data.aws_caller_identity.current.account_id)
  only_pull_accounts     = formatlist("arn:aws:iam::%s:root", var.only_pull_accounts)
  push_and_pull_accounts = formatlist("arn:aws:iam::%s:root", var.push_and_pull_accounts)

  private_repos = {
    for name, config in var.repo_details :
    name => config if config.repository_type == "private"
  }

  public_repos = {
    for name, config in var.repo_details :
    name => config if config.repository_type == "public"
  }

  # Per-repo effective settings — fall back to module-level defaults when not set per-repo
  effective_repo_settings = {
    for name, config in local.private_repos : name => {
      image_tag_mutability = coalesce(config.image_tag_mutability, var.image_tag_mutability)
      encryption_type      = coalesce(config.encryption_type, var.encryption_type)
      kms_key_arn          = try(coalesce(config.kms_key_arn, var.kms_key_arn), null)
    }
  }

  # Per-repo tags with Name always set to the repo key
  effective_repo_tags = {
    for name, config in local.private_repos : name =>
    merge(coalesce(config.tags, {}), { Name = name })
  }
}
