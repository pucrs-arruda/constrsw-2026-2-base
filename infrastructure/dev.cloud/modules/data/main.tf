locals {
  postgres_databases = toset([
    "classes",
    "courses",
    "lessons",
    "professors",
    "reservations",
    "resources",
    "rooms",
    "students",
    "keycloak",
  ])
}

resource "random_password" "aurora_master" {
  length  = 32
  special = false
}

resource "random_password" "database" {
  for_each = local.postgres_databases
  length   = 32
  special  = false
}

resource "random_password" "docdb" {
  length  = 32
  special = false
}

resource "random_password" "keycloak_admin" {
  length  = 32
  special = false
}

resource "aws_security_group" "aurora" {
  name        = "${var.name}-aurora"
  description = "Aurora PostgreSQL privado. Sem acesso publico."
  vpc_id      = var.vpc_id
  tags        = merge(var.tags, { Name = "${var.name}-aurora" })
}

resource "aws_vpc_security_group_ingress_rule" "aurora_from_cluster" {
  security_group_id            = aws_security_group.aurora.id
  referenced_security_group_id = var.cluster_security_group_id
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
  description                  = "PostgreSQL a partir dos nodes do EKS. A NetworkPolicy limita quais pods."
}

resource "aws_vpc_security_group_egress_rule" "aurora" {
  security_group_id = aws_security_group.aurora.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_db_subnet_group" "aurora" {
  name       = "${var.name}-aurora"
  subnet_ids = var.private_subnet_ids
  tags       = var.tags
}

resource "aws_rds_cluster_parameter_group" "aurora" {
  name        = "${var.name}-aurora-pg16"
  family      = "aurora-postgresql16"
  description = "Exige TLS. Nao reproduz host auth trust."

  parameter {
    name  = "rds.force_ssl"
    value = "1"
  }

  tags = var.tags
}

resource "aws_secretsmanager_secret" "aurora_master" {
  name       = "constrsw/dev/aurora/master"
  kms_key_id = var.kms_key_arn
  tags       = var.tags
}

resource "aws_rds_cluster" "aurora" {
  cluster_identifier = "${var.name}-aurora"
  engine             = "aurora-postgresql"
  engine_mode        = "provisioned"
  engine_version     = var.aurora_engine_version
  database_name      = "postgres"
  master_username    = "constrsw_admin"
  master_password    = random_password.aurora_master.result

  db_subnet_group_name            = aws_db_subnet_group.aurora.name
  vpc_security_group_ids          = [aws_security_group.aurora.id]
  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.aurora.name

  storage_encrypted = true
  kms_key_id        = var.kms_key_arn

  backup_retention_period = 1
  preferred_backup_window = "03:00-04:00"
  skip_final_snapshot     = true
  deletion_protection     = false
  copy_tags_to_snapshot   = true

  enabled_cloudwatch_logs_exports = ["postgresql"]

  serverlessv2_scaling_configuration {
    min_capacity             = var.aurora_auto_pause ? 0 : 0.5
    max_capacity             = 2
    seconds_until_auto_pause = var.aurora_auto_pause ? 300 : null
  }

  tags = var.tags
}

resource "aws_rds_cluster_instance" "aurora" {
  identifier          = "${var.name}-aurora-1"
  cluster_identifier  = aws_rds_cluster.aurora.id
  instance_class      = "db.serverless"
  engine              = aws_rds_cluster.aurora.engine
  engine_version      = aws_rds_cluster.aurora.engine_version
  publicly_accessible = false

  tags = var.tags
}

resource "aws_secretsmanager_secret_version" "aurora_master" {
  secret_id = aws_secretsmanager_secret.aurora_master.id
  secret_string = jsonencode({
    username = aws_rds_cluster.aurora.master_username
    password = random_password.aurora_master.result
    host     = aws_rds_cluster.aurora.endpoint
    port     = 5432
    dbname   = "postgres"
  })
}

resource "aws_secretsmanager_secret" "database" {
  for_each   = local.postgres_databases
  name       = "constrsw/dev/aurora/${each.key}"
  kms_key_id = var.kms_key_arn
  tags       = var.tags
}

resource "aws_secretsmanager_secret_version" "database" {
  for_each  = local.postgres_databases
  secret_id = aws_secretsmanager_secret.database[each.key].id
  secret_string = jsonencode({
    username = each.key
    password = random_password.database[each.key].result
    host     = aws_rds_cluster.aurora.endpoint
    port     = 5432
    dbname   = each.key
  })
}

resource "aws_secretsmanager_secret" "keycloak_admin" {
  name       = "constrsw/dev/keycloak/admin"
  kms_key_id = var.kms_key_arn
  tags       = var.tags
}

resource "aws_secretsmanager_secret_version" "keycloak_admin" {
  secret_id = aws_secretsmanager_secret.keycloak_admin.id
  secret_string = jsonencode({
    username = "admin"
    password = random_password.keycloak_admin.result
  })
}

resource "aws_security_group" "docdb" {
  name        = "${var.name}-docdb"
  description = "DocumentDB privado com TLS."
  vpc_id      = var.vpc_id
  tags        = merge(var.tags, { Name = "${var.name}-docdb" })
}

resource "aws_vpc_security_group_ingress_rule" "docdb_from_cluster" {
  security_group_id            = aws_security_group.docdb.id
  referenced_security_group_id = var.cluster_security_group_id
  ip_protocol                  = "tcp"
  from_port                    = 27017
  to_port                      = 27017
  description                  = "DocumentDB a partir dos nodes. So o employees passa na NetworkPolicy."
}

resource "aws_vpc_security_group_egress_rule" "docdb" {
  security_group_id = aws_security_group.docdb.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_docdb_subnet_group" "this" {
  name       = "${var.name}-docdb"
  subnet_ids = var.private_subnet_ids
  tags       = var.tags
}

resource "aws_docdb_cluster_parameter_group" "this" {
  family      = "docdb5.0"
  name        = "${var.name}-docdb"
  description = "TLS obrigatorio."

  parameter {
    name  = "tls"
    value = "enabled"
  }

  tags = var.tags
}

resource "aws_docdb_cluster" "this" {
  cluster_identifier = "${var.name}-docdb"
  engine             = "docdb"
  engine_version     = "5.0.0"
  master_username    = "employees"
  master_password    = random_password.docdb.result

  db_subnet_group_name            = aws_docdb_subnet_group.this.name
  vpc_security_group_ids          = [aws_security_group.docdb.id]
  db_cluster_parameter_group_name = aws_docdb_cluster_parameter_group.this.name

  storage_encrypted = true
  kms_key_id        = var.kms_key_arn

  backup_retention_period = 1
  skip_final_snapshot     = true
  deletion_protection     = false

  enabled_cloudwatch_logs_exports = ["audit", "profiler"]

  tags = var.tags
}

resource "aws_docdb_cluster_instance" "this" {
  identifier         = "${var.name}-docdb-1"
  cluster_identifier = aws_docdb_cluster.this.id
  instance_class     = "db.t4g.medium"

  tags = var.tags
}

resource "aws_secretsmanager_secret" "docdb" {
  name       = "constrsw/dev/docdb/employees"
  kms_key_id = var.kms_key_arn
  tags       = var.tags
}

resource "aws_secretsmanager_secret_version" "docdb" {
  secret_id = aws_secretsmanager_secret.docdb.id
  secret_string = jsonencode({
    username = aws_docdb_cluster.this.master_username
    password = random_password.docdb.result
    host     = aws_docdb_cluster.this.endpoint
    port     = 27017
    dbname   = "employees"
  })
}
