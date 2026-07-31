variable "create_secret" {
  description = "Controla si se crea el secreto y sus recursos asociados"
  type        = bool
  default     = true
}

variable "secret_name" {
  description = "Nombre del secreto en AWS Secrets Manager"
  type        = string
}

variable "secret_description" {
  description = "Descripción del secreto"
  type        = string
  default     = ""
}

variable "kms_key_id" {
  description = "ARN/ID de la llave KMS para cifrar el secreto"
  type        = string
}

variable "generate_random_password" {
  description = "Genera un password aleatorio (true) o usa el provisto en secret_password (false)"
  type        = bool
  default     = true
}

variable "random_password_length" {
  description = "Longitud del password aleatorio"
  type        = number
  default     = 16
}

variable "random_password_special" {
  description = "Incluir caracteres especiales en el password aleatorio"
  type        = bool
  default     = true
}

variable "random_password_override_special" {
  description = "Set de caracteres especiales permitidos. Excluye '/', '@', '\"' y espacio, prohibidos por RDS para el master password"
  type        = string
  default     = "!#$%^&*()-_=+[]{}<>:?"
}

variable "secret_username" {
  description = "Username a almacenar en el secreto"
  type        = string
}

variable "secret_password" {
  description = "Password a almacenar si generate_random_password = false"
  type        = string
  default     = ""
  sensitive   = true
}

variable "secret_engine" {
  description = "Motor de base de datos asociado al secreto"
  type        = string
  default     = ""
}

variable "secret_dbname" {
  description = "Nombre de la base de datos asociada al secreto"
  type        = string
  default     = ""
}

variable "secret_access_arns" {
  description = "ARNs autorizados a leer el secreto (GetSecretValue/DescribeSecret). Lista vacía = sin statement Allow, acceso gobernado solo por IAM"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags adicionales para el secreto"
  type        = map(string)
  default     = {}
}