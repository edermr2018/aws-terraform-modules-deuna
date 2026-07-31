output "username" {
  description = "The username stored in the secret"
  value       = jsondecode(data.aws_secretsmanager_secret_version.secret_version.secret_string)["username"]
}

output "password" {
  description = "The password stored in the secret"
  value       = jsondecode(data.aws_secretsmanager_secret_version.secret_version.secret_string)["password"]
}

output "secret_arn" {
  description = "The ARN of the secret"
  value       = data.aws_secretsmanager_secret.secret.arn
}

output "secret_name" {
  description = "The name of the secret"
  value       = data.aws_secretsmanager_secret.secret.name
}