output "secret_arn" {
  description = "ARN del secreto"
  value       = one(aws_secretsmanager_secret.this[*].arn)
}

output "secret_name" {
  description = "Nombre del secreto"
  value       = one(aws_secretsmanager_secret.this[*].name)
}

output "username" {
  description = "Username almacenado en el secreto"
  value       = var.secret_username
}

output "password" {
  description = "Password almacenado en el secreto (para consumo del módulo RDS vía dependency)"
  value       = var.generate_random_password ? one(random_password.this[*].result) : var.secret_password
  sensitive   = true
}