resource "aws_db_subnet_group" "this" {
  name       = "${var.cluster_identifier}-subnet-group"
  subnet_ids = var.private_subnet_ids

  tags = merge(var.tags, {
    "Name"        = "${var.cluster_identifier}-subnet-group"
    "Environment" = var.environment
    "CreatedBy"   = "Terraform"
    "Description" = "Subnet group for RDS cluster"
  })
}

resource "aws_rds_cluster_parameter_group" "this" {
  name        = "${var.cluster_identifier}-parameter-group"
  family      = var.db_parameter_group_family
  description = "RDS cluster parameter group for ${var.cluster_identifier}"

  tags = merge(var.tags, {
    "Name"        = "${var.cluster_identifier}-parameter-group"
    "Environment" = var.environment
    "CreatedBy"   = "Terraform"
  })
}

# SG dedicado del cluster: solo acepta 5432 desde los SGs/CIDRs autorizados.
# Sin fuentes autorizadas, queda sin ingress (zero-trust por defecto).
resource "aws_security_group" "db" {
  name        = "${var.cluster_identifier}-sg"
  description = "Acceso a Aurora PostgreSQL - solo fuentes autorizadas"
  vpc_id      = var.vpc_id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    "Name"        = "${var.cluster_identifier}-sg"
    "Environment" = var.environment
    "CreatedBy"   = "Terraform"
  })
}

resource "aws_security_group_rule" "ingress_from_sgs" {
  for_each                 = toset(var.allowed_security_group_ids)
  type                     = "ingress"
  from_port                = var.db_port
  to_port                  = var.db_port
  protocol                 = "tcp"
  security_group_id        = aws_security_group.db.id
  source_security_group_id = each.value
}

resource "aws_rds_cluster" "this" {
  cluster_identifier              = var.cluster_identifier
  engine                          = var.db_engine
  engine_version                  = var.db_engine_version
  database_name                   = var.db_name
  master_username                 = var.db_username
  master_password                 = var.db_password
  db_subnet_group_name            = aws_db_subnet_group.this.name
  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.this.name
  vpc_security_group_ids          = concat([aws_security_group.db.id], var.vpc_security_group_ids)
  port                            = var.db_port

  backup_retention_period = var.backup_retention_period
  preferred_backup_window = var.preferred_backup_window
  skip_final_snapshot     = var.skip_final_snapshot

  storage_encrypted     = var.storage_encrypted
  kms_key_id            = var.kms_key_id
  copy_tags_to_snapshot = var.copy_tags_to_snapshot

  deletion_protection       = var.deletion_protection
  final_snapshot_identifier = var.final_snapshot_identifier
  apply_immediately         = var.apply_immediately

  tags = merge(var.tags, {
    "Name"        = "${var.cluster_identifier}-cluster"
    "Environment" = var.environment
    "CreatedBy"   = "Terraform"
  })
}

# Writer: siempre 1. En Aurora todas las instancias apuntan al MISMO cluster;
# la primera creada actúa como writer.
resource "aws_rds_cluster_instance" "writer" {
  identifier           = "${var.cluster_identifier}-writer-1"
  cluster_identifier   = aws_rds_cluster.this.id
  instance_class       = var.instance_class
  engine               = var.db_engine
  engine_version       = var.db_engine_version
  publicly_accessible  = var.publicly_accessible
  db_subnet_group_name = aws_db_subnet_group.this.name
  apply_immediately    = var.apply_immediately

  tags = merge(var.tags, {
    "Name"        = "${var.cluster_identifier}-writer-1"
    "Environment" = var.environment
    "CreatedBy"   = "Terraform"
    "Description" = "RDS cluster writer instance"
  })
}

# Readers: 0..N según reader_count (0 en stage para costo, >=1 en prod).
resource "aws_rds_cluster_instance" "reader" {
  count                = var.reader_count
  identifier           = "${var.cluster_identifier}-reader-${count.index + 1}"
  cluster_identifier   = aws_rds_cluster.this.id
  instance_class       = var.instance_class
  engine               = var.db_engine
  engine_version       = var.db_engine_version
  publicly_accessible  = var.publicly_accessible
  db_subnet_group_name = aws_db_subnet_group.this.name
  apply_immediately    = var.apply_immediately

  # Los readers se crean después del writer para que el writer sea el primero.
  depends_on = [aws_rds_cluster_instance.writer]

  tags = merge(var.tags, {
    "Name"        = "${var.cluster_identifier}-reader-${count.index + 1}"
    "Environment" = var.environment
    "CreatedBy"   = "Terraform"
    "Description" = "RDS cluster reader instance"
  })
}