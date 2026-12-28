# Receive VPC ID from VPC module
variable "vpc_id" {
  description = "ID of the VPC"
  type        = string
}


# Receive public subnet IDs from VPC module
variable "public_subnet_ids" {
  description = "Public subnet IDs for ALB"
  type        = list(string)
}


# Receive ALB Security Group ID
variable "alb_sg_id" {
  description = "Security Group ID for ALB"
  type        = string
}