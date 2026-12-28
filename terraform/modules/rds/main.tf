# 1. Create RDS Subnet Group
# Specifies private database subnets for RDS.
resource "aws_db_subnet_group" "db" {
  name = "project-db-subnet-group"

  subnet_ids = var.db_subnet_ids

  tags = {
    Name = "project-db-subnet-group"
  }
}


# 2. Create MySQL RDS Instance
resource "aws_db_instance" "mysql" {
  identifier = "project-mysql-db"

  # Database engine and instance configuration
  engine         = "mysql"
  instance_class = var.db_instance_class

  # Database storage configuration
  allocated_storage = 20
  storage_type      = "gp3"
  storage_encrypted = true

  # Database credentials
  db_name  = var.db_name
  username = var.db_username
  password = var.db_password

  # MySQL default port
  port = 3306

  # Attach private database subnet group
  db_subnet_group_name = aws_db_subnet_group.db.name

  # Attach RDS Security Group
  vpc_security_group_ids = [var.rds_sg_id]

  # Disable public access for security
  publicly_accessible = false

  # Use Single-AZ deployment to reduce cost
  multi_az = false

  # Enable automated backups for one day
  backup_retention_period = 1

  # Skip final snapshot during deletion for this lab
  skip_final_snapshot = true

  # Allow Terraform to destroy the database
  deletion_protection = false

  tags = {
    Name = "project-mysql-db"
  }
}