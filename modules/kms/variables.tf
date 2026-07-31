variable "name" {
  description = "Nombre lógico de la llave (usado en alias y tags). Ej: deuna-data-key"
  type        = string
}

variable "description" {
  description = "Descripción de la llave KMS"
  type        = string
  default     = "Symmetric KMS key managed by Terraform"
}

variable "key_admin_arns" {
  description = "ARNs de roles/usuarios IAM con permisos administrativos completos sobre la llave (kms:*). Debe ser un conjunto reducido (ej. rol de plataforma/infra)."
  type        = list(string)
}

variable "key_usage_arns" {
  description = "ARNs de roles IAM autorizados a usar la llave para cifrar/descifrar (Encrypt, Decrypt, GenerateDataKey*, DescribeKey). Ej: rol de tarea ECS, rol de RDS, rol de Secrets Manager rotation."
  type        = list(string)
  default     = []
}

variable "key_service_principals" {
  description = "Service principals de AWS autorizados a usar la llave vía grants (ej. s3.amazonaws.com, rds.amazonaws.com, secretsmanager.amazonaws.com)."
  type        = list(string)
  default     = []
}

variable "enable_key_rotation" {
  description = "Habilita la rotación automática anual de la llave (requisito del caso)."
  type        = bool
  default     = true
}

variable "deletion_window_in_days" {
  description = "Días de espera antes de eliminar la llave de forma definitiva (7-30)."
  type        = number
  default     = 30

  validation {
    condition     = var.deletion_window_in_days >= 7 && var.deletion_window_in_days <= 30
    error_message = "deletion_window_in_days debe estar entre 7 y 30 días."
  }
}

variable "tags" {
  description = "Tags de clasificación (ej. data-classification = confidential, owner, cost-center, environment)."
  type        = map(string)
  default     = {}
}