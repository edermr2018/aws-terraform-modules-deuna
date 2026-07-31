variable "cluster_identifier" {
  description = "The cluster identifier for the RDS cluster."
  type        = string
}

variable "vpc_id" {
  description = "The VPC ID where the cluster security group is created."
  type        = string
}

variable "private_subnet_ids" {
  description = "A list of private subnet IDs for the RDS cluster."
  type        = list(string)
}

variable "allowed_security_group_ids" {
  description = "Security groups allowed to reach the cluster on db_port (e.g. the ECS app SG). Empty = no ingress (zero-trust default)."
  type        = list(string)
  default     = []
}

variable "db_port" {
  description = "Port the cluster listens on."
  type        = number
  default     = 5432
}

variable "environment" {
  description = "The environment for the RDS cluster (e.g., dev, staging, prod)."
  type        = string
}

variable "tags" {
  description = "A map of tags to assign to the RDS cluster and related resources."
  type        = map(string)
  default     = {}
}

variable "instance_class" {
  description = "The instance class for the RDS cluster instances."
  type        = string
}

variable "reader_count" {
  description = "Number of reader instances (0 in stage for cost, >=1 in prod for HA)."
  type        = number
  default     = 0
}

variable "db_parameter_group_family" {
  description = "The family of the DB parameter group."
  type        = string
}

variable "db_engine" {
  description = "The database engine for the RDS cluster."
  type        = string
  default     = "aurora-postgresql"
}

variable "db_engine_version" {
  description = "The version of the database engine."
  type        = string
}

variable "db_name" {
  description = "The name of the database to create when the RDS cluster is created."
  type        = string
}

variable "db_username" {
  description = "The master username for the RDS cluster."
  type        = string
}

variable "db_password" {
  description = "The master password for the RDS cluster."
  type        = string
  sensitive   = true
}

variable "vpc_security_group_ids" {
  description = "Additional security group IDs to attach to the cluster (the module always creates and attaches its own)."
  type        = list(string)
  default     = []
}

variable "backup_retention_period" {
  description = "The number of days to retain backups for the RDS cluster."
  type        = number
  default     = 7
}

variable "preferred_backup_window" {
  description = "The daily time range during which automated backups are created."
  type        = string
  default     = "03:00-04:00"
}

variable "skip_final_snapshot" {
  description = "Determines whether a final DB snapshot is created before the RDS cluster is deleted."
  type        = bool
  default     = true
}

variable "storage_encrypted" {
  description = "Specifies whether the RDS cluster is encrypted."
  type        = bool
  default     = true
}

variable "kms_key_id" {
  description = "The ARN of the KMS key to use for encryption."
  type        = string
  default     = null
}

variable "copy_tags_to_snapshot" {
  description = "Specifies whether to copy tags to snapshots of the RDS cluster."
  type        = bool
  default     = true
}

variable "deletion_protection" {
  description = "Specifies whether deletion protection is enabled for the RDS cluster."
  type        = bool
  default     = false
}

variable "final_snapshot_identifier" {
  description = "The identifier for the final snapshot when the RDS cluster is deleted."
  type        = string
  default     = null
}

variable "apply_immediately" {
  description = "Specifies whether to apply changes immediately or during the next maintenance window."
  type        = bool
  default     = false
}

variable "publicly_accessible" {
  description = "Specifies whether the RDS cluster instances are publicly accessible."
  type        = bool
  default     = false
}