variable "bucket_name" {
    description = "The name of the S3 bucket"
    type        = string    
}

variable "create_bucket" {
    description = "A boolean that indicates whether to create the S3 bucket"
    type        = bool
    default     = true
}

variable "tags" {
    description = "A map of tags to assign to the bucket"
    type        = map(string)
    default     = {}
}

variable "force_destroy" {
    description = "A boolean that indicates all objects should be deleted from the bucket so that the bucket can be destroyed without error"
    type        = bool
}

variable "acl" {
    description = "The ACL to apply to the S3 bucket"
    type        = string
}

variable "enable_versioning" {
    description = "A boolean that indicates whether versioning should be enabled for the S3 bucket"
    type        = bool
}

variable "encryption_algorithm" {
    description = "The algorithm to use for server-side encryption"
    type        = string
}

variable "block_public_policy" {
    description = "A boolean that indicates whether to block public bucket policies"
    type        = bool
    default     = true
}

variable "ignore_public_acls" {
    description = "A boolean that indicates whether to ignore public ACLs"
    type        = bool
    default     = true
}

variable "restrict_public_buckets" {
    description = "A boolean that indicates whether to restrict public bucket access"
    type        = bool
    default     = true
}

variable "ignore_public_acls" {
    description = "A boolean that indicates whether to ignore public ACLs"
    type        = bool
    default     = true
}

variable "restrict_public_buckets" {
    description = "A boolean that indicates whether to restrict public bucket access"
    type        = bool
    default     = true
}


variable "owner_controls" {
    description = "A string that indicates the object ownership setting for the S3 bucket"
    type        = string
    default     = ""
}
variable "enable_versioning" {
    description = "A boolean that indicates whether versioning should be enabled for the S3 bucket"
    type        = bool
    default     = false
}

variable "bucket_policy" {
    description = "A JSON string that represents the bucket policy to apply to the S3 bucket"
    type        = string
    default     = ""
}

variable "kms_master_key_id" {
    description = "The ID of the AWS KMS master key to use for server-side encryption"
    type        = string
    default     = ""
}

variable "bucket_key_enabled" {
    description = "A boolean that indicates whether to enable S3 Bucket Key for server-side encryption"
    type        = bool
    default     = true
}

variable "object_expiration" {
    description = "The number of days after which to expire objects in the S3 bucket"
    type        = number
    default     = 0
}

variable "noncurrent_version_expiration" {
    description = "The number of days after which to expire noncurrent versions of objects in the S3 bucket"
    type        = number
    default     = 90
}

variable "abort_incomplete_multipart_upload" {
    description = "The number of days after which to abort incomplete multipart uploads in the S3 bucket"
    type        = number
    default     = 7
}

variable "lifecycle_rules" {
    description = "A list of lifecycle rules to apply to the S3 bucket"
    type        = list(object({
        id      = string
        status  = string
        filter  = object({
            prefix = string
        })
        transition = list(object({
            days          = number
            storage_class = string
        }))
        expiration = object({
            days = number
        })
        noncurrent_version_expiration = object({
            days = number
        })
        abort_incomplete_multipart_upload = object({
            days_after_initiation = number
        })
    }))
    default     = []
  
}