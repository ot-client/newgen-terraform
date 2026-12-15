output "private_repositories" {
  description = "Map of private repository names to their name, URL, and ARN."
  value = {
    for name, repo in aws_ecr_repository.ecr_private_repo : name => {
      name                 = name
      url                  = repo.repository_url
      arn                  = repo.arn
      image_tag_mutability = repo.image_tag_mutability
      encryption_type      = repo.encryption_configuration[0].encryption_type
    }
  }
}

output "public_repositories" {
  description = "Map of public repository names to their name and URL."
  value = {
    for name, repo in aws_ecrpublic_repository.ecr_public_repo : name => {
      name = name
      url  = repo.repository_uri
    }
  }
}

output "replication_configuration_id" {
  description = "ID of the ECR replication configuration (registry ID), if configured."
  value       = length(aws_ecr_replication_configuration.this) > 0 ? aws_ecr_replication_configuration.this[0].id : null
}
