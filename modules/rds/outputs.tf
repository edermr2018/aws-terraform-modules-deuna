output "cluster_id" {
  description = "The ID of the RDS cluster"
  value       = aws_rds_cluster.this.id
}

output "cluster_arn" {
  description = "The ARN of the RDS cluster"
  value       = aws_rds_cluster.this.arn
}

output "cluster_endpoint" {
  description = "Writer endpoint (lecturas y escrituras)"
  value       = aws_rds_cluster.this.endpoint
}

output "cluster_reader_endpoint" {
  description = "Reader endpoint (balancea entre readers; sin readers apunta al writer)"
  value       = aws_rds_cluster.this.reader_endpoint
}

output "cluster_port" {
  description = "The port of the RDS cluster"
  value       = aws_rds_cluster.this.port
}

output "writer_instance_id" {
  description = "ID de la instancia writer"
  value       = aws_rds_cluster_instance.writer.id
}

output "reader_instance_ids" {
  description = "IDs de las instancias reader"
  value       = aws_rds_cluster_instance.reader[*].id
}

output "security_group_id" {
  description = "SG dedicado del cluster (para autorizar futuros orígenes, ej. SG-App de ECS)"
  value       = aws_security_group.db.id
}