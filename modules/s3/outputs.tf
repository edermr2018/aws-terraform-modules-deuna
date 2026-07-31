output "bucket_name" {
  description = "Nombre del bucket"
  value       = one(aws_s3_bucket.this[*].bucket)
}

output "bucket_arn" {
  description = "ARN del bucket"
  value       = one(aws_s3_bucket.this[*].arn)
}

output "bucket_domain_name" {
  description = "Domain name del bucket"
  value       = one(aws_s3_bucket.this[*].bucket_domain_name)
}