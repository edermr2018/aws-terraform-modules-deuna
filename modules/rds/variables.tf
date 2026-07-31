variable "cluster_identifier" {
  description = "The cluster identifier for the RDS cluster."
  type        = string  
}

variable "private_subnet_ids" {
  description = "A list of private subnet IDs for the RDS cluster."
  type        = list(string)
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

variable "db_parameter_group_family" {
  description = "The family of the DB parameter group."
  type        = string
}

variable "db_engine" {
  description = "The database engine for the RDS cluster (e.g., aurora, aurora-mysql, aurora-postgresql)."
  type        = string
  default     = "postgresql"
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
  description = "A list of VPC security group IDs to associate with the RDS cluster."
  type        = list(string)
}

variable "backup_retention_period" {
  description = "The number of days to retain backups for the RDS cluster."
  type        = number
  default     = 1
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


variable "instance_count" {
  description = "The number of instances to create in the RDS cluster."
  type        = number
  default     = 1
}

variable "publicly_accessible" {
  description = "Specifies whether the RDS cluster instances are publicly accessible."
  type        = bool
  default     = false
}