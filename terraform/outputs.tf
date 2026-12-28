# Application URL
output "application_url" {
  description = "URL to access the application"
  value       = "http://${module.alb.alb_dns_name}"
}


# VPC ID
output "vpc_id" {
  value = module.vpc.vpc_id
}


# Auto Scaling Group name
output "asg_name" {
  value = module.ec2.asg_name
}


# RDS database hostname
output "rds_endpoint" {
  value = module.rds.rds_endpoint
}


# Database name
output "database_name" {
  value = module.rds.database_name
}


# Database port
output "database_port" {
  value = module.rds.db_port
}