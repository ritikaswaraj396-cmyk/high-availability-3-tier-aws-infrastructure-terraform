# Receive private database subnet IDs
variable "db_subnet_ids" {
  description = "Private database subnet IDs"
  type        = list(string)
}


# Receive RDS Security Group ID
variable "rds_sg_id" {
  description = "Security Group ID for RDS"
  type        = string
}


# RDS instance type
variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}


# Database name
variable "db_name" {
  description = "MySQL database name"
  type        = string
  default     = "projectdb"
}


# Database username
variable "db_username" {
  description = "Database administrator username"
  type        = string
  default     = "dbadmin"
}


# Database password
variable "db_password" {
  description = "Database administrator password"
  type        = string
  sensitive   = true
}