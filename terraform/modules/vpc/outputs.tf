# Return VPC ID
output "vpc_id" {
  value = aws_vpc.main.id
}

# Return public subnet IDs
output "public_subnet_ids" {
  value = aws_subnet.public[*].id
}

# Return private application subnet IDs
output "app_subnet_ids" {
  value = aws_subnet.app[*].id
}

# Return private database subnet IDs
output "db_subnet_ids" {
  value = aws_subnet.db[*].id
}