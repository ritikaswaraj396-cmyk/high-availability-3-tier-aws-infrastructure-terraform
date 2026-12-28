# EC2 instance type
variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}


# Receive EC2 Security Group ID
variable "ec2_sg_id" {
  description = "Security Group ID for EC2"
  type        = string
}


# Receive private application subnet IDs
variable "app_subnet_ids" {
  description = "Private application subnet IDs"
  type        = list(string)
}


# Receive ALB Target Group ARN
variable "target_group_arn" {
  description = "ARN of ALB Target Group"
  type        = string
}


# Receive application installation script
variable "user_data" {
  description = "EC2 application installation script"
  type        = string
}


# Minimum number of EC2 instances
variable "min_size" {
  type    = number
  default = 2
}


# Desired number of EC2 instances
variable "desired_capacity" {
  type    = number
  default = 2
}


# Maximum number of EC2 instances
variable "max_size" {
  type    = number
  default = 4
}