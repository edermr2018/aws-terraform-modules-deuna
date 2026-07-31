variable "generate_random_password" {
  description = "Whether to generate a random password or use the provided one"
  type        = bool
  default     = true
  
}

variable "random_password_length" {
  description = "Length of the random password to generate"
  type        = number
  default     = 16
}

variable "random_password_special" {
  description = "Whether to include special characters in the random password"
  type        = bool
  default     = true
}

variable "random_password_override_special" {
  description = "Override the default special characters for the random password"
  type        = string
  default     = "!@#$%^&*()-_=+[]{}|;:,.<>?/"
}

variable "create_secret" {
  description = "Whether to create the secret in AWS Secrets Manager"
  type        = bool
  default     = true
}

variable "secret_name" {
  description = "The name of the secret in AWS Secrets Manager"
  type        = string
}

variable "secret_description" {
  description = "The description of the secret in AWS Secrets Manager"
  type        = string
  default     = ""
}

variable "kms_key_id" {
  description = "The KMS key ID to encrypt the secret"
  type        = string
}

variable "secret_username" {
  description = "The username to store in the secret"
  type        = string
}

variable "tags" {
  description = "A map of tags to assign to the secret"
  type        = map(string)
  default     = {}
}

variable "secret_engine" {
  description = "The database engine associated with the secret"
  type        = string
  default     = ""
}

variable "secret_dbname" {
  description = "The database name associated with the secret"
  type        = string
  default     = ""
}

variable "secret_access_arns" {
  description = "A list of ARNs that are allowed to access the secret"
  type        = list(string)
  default     = []
}

variable "secret_password" {
  description = "The password to store in the secret (if not generating a random one)"
  type        = string
  default     = ""
}