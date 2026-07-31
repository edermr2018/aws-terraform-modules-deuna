resource "aws_db_subnet_group" "this" {
  name       = "${var.cluster_identifier}-subnet-group"
  subnet_ids = var.private_subnet_ids

  tags = merge(
    var.tags,
    {
      "Name" = "${var.cluster_identifier}-subnet-group"
      "Environment" = var.environment
      "CreatedBy" = "Terraform"
      "Description" = "Subnet group for RDS cluster"
    },
  )
}

resource "aws_rds_cluster_parameter_group" "this" {
  name        = "${var.cluster_identifier}-parameter-group"
  family      = var.db_parameter_group_family
  description = "RDS cluster parameter group for ${var.cluster_identifier}"

  tags = merge(
    var.tags,
    {
      "Name" = "${var.cluster_identifier}-parameter-group"
      "Environment" = var.environment
      "CreatedBy" = "Terraform"
    },
  )
}

resource "aws_rds_cluster" "this" {
  cluster_identifier      = var.cluster_identifier
  engine                  = var.db_engine
  engine_version          = var.db_engine_version
  database_name           = var.db_name
  master_username         = var.db_username
  master_password         = var.db_password
  db_subnet_group_name    = aws_db_subnet_group.this.name
  vpc_security_group_ids  = var.vpc_security_group_ids
  backup_retention_period = var.backup_retention_period
  preferred_backup_window = var.preferred_backup_window
  skip_final_snapshot     = var.skip_final_snapshot

  storage_encrypted = var.storage_encrypted
  kms_key_id        = var.kms_key_id
  copy_tags_to_snapshot = var.copy_tags_to_snapshot

  deletion_protection = var.deletion_protection
  final_snapshot_identifier = var.final_snapshot_identifier
  apply_immediately = var.apply_immediately


  tags = merge(
    var.tags,
    {
      "Name" = "${var.cluster_identifier}-cluster"
      "Environment" = var.environment
      "CreatedBy" = "Terraform"
    },
  )
}


resource "aws_rds_cluster_instance" "writer" {
  count              = var.instance_count == true ? 1 : 0
  identifier         = "${var.cluster_identifier}-writer-${count.index + 1}"
  cluster_identifier = aws_rds_cluster.writer.id
  instance_class     = var.instance_class
  engine             = var.db_engine
  engine_version     = var.db_engine_version
  publicly_accessible = var.publicly_accessible
  db_subnet_group_name = aws_db_subnet_group.this.name

  apply_immediately = var.apply_immediately 

  tags = merge(
    var.tags,
    {
      "Name" = "${var.cluster_identifier}-writer-${count.index + 1}"
      "Environment" = var.environment
      "CreatedBy" = "Terraform"
      "Description" = "RDS cluster instance"
    },
  )
}

resource "aws_rds_cluster_instance" "reader" {
  count              = var.instance_count == true ? 1 : 0
  identifier         = "${var.cluster_identifier}-reader-${count.index + 1}"
  cluster_identifier = aws_rds_cluster.reader.id
  instance_class     = var.instance_class
  engine             = var.db_engine
  engine_version     = var.db_engine_version
  publicly_accessible = var.publicly_accessible
  db_subnet_group_name = aws_db_subnet_group.this.name

  apply_immediately = var.apply_immediately 

  tags = merge(
    var.tags,
    {
      "Name" = "${var.cluster_identifier}-reader-${count.index + 1}"
      "Environment" = var.environment
      "CreatedBy" = "Terraform"
      "Description" = "RDS cluster instance"
    },
  )
}