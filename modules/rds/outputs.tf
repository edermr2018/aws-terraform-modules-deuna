output "cluster_id" {
  description = "The ID of the RDS cluster"
  value       = aws_rds_cluster.this.id
}

output "cluster_endpoint" {
  description = "The endpoint of the RDS cluster"
  value       = aws_rds_cluster.this.endpoint
}

output "cluster_writer_endpoint" {
  description = "The writer endpoint of the RDS cluster"
  value       = aws_rds_cluster.writer.endpoint
}

output "cluster_reader_endpoint" {
  description = "The reader endpoint of the RDS cluster"
  value       = aws_rds_cluster.reader.reader_endpoint
}

output "cluster_port" {
  description = "The port of the RDS cluster"
  value       = aws_rds_cluster.this.port
}

output "cluster_arn_writer" {
  description = "The ARN of the RDS cluster"
  value       = aws_rds_cluster.writer.arn
}

output "cluster_arn_reader" {
  description = "The ARN of the RDS cluster"
  value       = aws_rds_cluster.reader.arn
}

output "security_group_ids" {
  description = "The security group IDs associated with the RDS cluster"
  value       = aws_rds_cluster.this.vpc_security_group_ids
}