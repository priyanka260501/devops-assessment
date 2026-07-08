# =========================================
# RDS Module: Private PostgreSQL/MySQL instance
# Accessible only from ECS security group
# =========================================

resource "aws_db_subnet_group" "this" {
  name       = "${var.project}-${var.environment}-db-subnet-group"
  subnet_ids = var.private_subnet_ids

  tags = {
    Name        = "${var.project}-${var.environment}-db-subnet-group"
    Environment = var.environment
  }
}

# ---------- RDS Security Group ----------
# Only allows inbound traffic from the ECS security group - never public.
resource "aws_security_group" "rds" {
  name        = "${var.project}-${var.environment}-rds-sg"
  description = "Allow DB access only from ECS tasks"
  vpc_id      = var.vpc_id

  ingress {
    description     = "Allow DB port from ECS security group only"
    from_port       = var.db_port
    to_port         = var.db_port
    protocol        = "tcp"
    security_groups = [var.ecs_security_group_id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project}-${var.environment}-rds-sg"
    Environment = var.environment
  }
}

# ---------- RDS Instance ----------
resource "aws_db_instance" "this" {
  identifier     = "${var.project}-${var.environment}-db"
  engine         = var.db_engine
  engine_version = var.db_engine_version
  instance_class = var.instance_class

  allocated_storage     = var.allocated_storage
  max_allocated_storage = var.max_allocated_storage
  storage_type          = "gp3"
  storage_encrypted     = true

  db_name  = var.db_name
  username = var.db_username
  password = var.db_password
  port     = var.db_port

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.rds.id]

  # RDS must never be publicly accessible - only reachable from ECS in private subnets
  publicly_accessible = false

  multi_az = var.multi_az

  backup_retention_period = var.backup_retention_period
  backup_window           = "03:00-04:00"
  maintenance_window      = "mon:04:30-mon:05:30"

  deletion_protection = var.deletion_protection
  skip_final_snapshot = var.deletion_protection ? false : true
  final_snapshot_identifier = var.deletion_protection ? "${var.project}-${var.environment}-final-snapshot" : null

  tags = {
    Name        = "${var.project}-${var.environment}-db"
    Environment = var.environment
  }
}
