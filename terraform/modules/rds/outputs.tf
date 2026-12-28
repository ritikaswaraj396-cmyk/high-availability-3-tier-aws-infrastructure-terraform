# Return RDS database hostname
output "rds_endpoint" {
  value = aws_db_instance.mysql.address
}


# Return database name
output "database_name" {
  value = aws_db_instance.mysql.db_name
}


# Return RDS instance identifier
output "db_instance_identifier" {
  value = aws_db_instance.mysql.identifier
}


# Return database port
output "db_port" {
  value = aws_db_instance.mysql.port
}