output "key_id" {
  description = "ID de la llave KMS"
  value       = aws_kms_key.this.key_id
}

output "key_arn" {
  description = "ARN de la llave KMS"
  value       = aws_kms_key.this.arn
}

output "alias_name" {
  description = "Alias de la llave (alias/<name>)"
  value       = aws_kms_alias.this.name
}

output "alias_arn" {
  description = "ARN del alias"
  value       = aws_kms_alias.this.arn
}