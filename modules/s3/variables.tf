variable "create_bucket" {
  description = "Controla si el bucket (y todos sus sub-recursos) se crean"
  type        = bool
  default     = true
}

variable "bucket_name" {
  description = "Nombre del bucket S3 (único globalmente)"
  type        = string
}

variable "force_destroy" {
  description = "Permite destruir el bucket aunque tenga objetos (solo ambientes no productivos)"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags adicionales para el bucket"
  type        = map(string)
  default     = {}
}

variable "enable_versioning" {
  description = "Habilita el versionado de objetos"
  type        = bool
  default     = true
}

variable "acl" {
  description = "ACL del bucket (solo se aplica si es 'private')"
  type        = string
  default     = "private"
}

variable "owner_controls" {
  description = "Object ownership: BucketOwnerEnforced, BucketOwnerPreferred u ObjectWriter. Vacío = no se crea el recurso"
  type        = string
  default     = "BucketOwnerEnforced"

  validation {
    condition     = contains(["", "BucketOwnerEnforced", "BucketOwnerPreferred", "ObjectWriter"], var.owner_controls)
    error_message = "owner_controls debe ser '', 'BucketOwnerEnforced', 'BucketOwnerPreferred' u 'ObjectWriter'."
  }
}

variable "encryption_algorithm" {
  description = "Algoritmo de cifrado por defecto: aws:kms o AES256"
  type        = string
  default     = "aws:kms"

  validation {
    condition     = contains(["aws:kms", "AES256"], var.encryption_algorithm)
    error_message = "encryption_algorithm debe ser 'aws:kms' o 'AES256'."
  }
}

variable "kms_master_key_id" {
  description = "ARN/ID de la llave KMS para cifrado (requerido si encryption_algorithm = aws:kms)"
  type        = string
  default     = null
}

variable "bucket_key_enabled" {
  description = "Habilita S3 Bucket Keys para reducir llamadas (y costo) a KMS"
  type        = bool
  default     = true
}

variable "bucket_policy" {
  description = "Bucket policy como objeto (se serializa con jsonencode)"
  type        = any
  default     = {}
}

variable "block_public_acls" {
  description = "Bloquea ACLs públicas nuevas"
  type        = bool
  default     = true
}

variable "ignore_public_acls" {
  description = "Ignora ACLs públicas existentes"
  type        = bool
  default     = true
}

variable "block_public_policy" {
  description = "Bloquea bucket policies públicas"
  type        = bool
  default     = true
}

variable "restrict_public_buckets" {
  description = "Restringe el acceso público aunque la policy lo permita"
  type        = bool
  default     = true
}

variable "lifecycle_rules" {
  description = "Lista de reglas de lifecycle. Lista vacía = no se crea la configuración"
  type        = any
  default     = []
}

variable "object_expiration" {
  description = "Días para expirar objetos vigentes. 0 = sin expiración"
  type        = number
  default     = 365
}

variable "noncurrent_version_expiration" {
  description = "Días para expirar versiones no vigentes"
  type        = number
  default     = 90
}

variable "abort_incomplete_multipart_upload" {
  description = "Días para abortar multipart uploads incompletos"
  type        = number
  default     = 7
}