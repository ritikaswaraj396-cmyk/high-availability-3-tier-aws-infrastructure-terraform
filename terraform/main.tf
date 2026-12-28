
module "vpc" {
  source = "./modules/vpc"

  # VPC CIDR block
  vpc_cidr = "10.0.0.0/16"

  # Availability Zones
  availability_zones = [
    "ap-south-1a",
    "ap-south-1b"
  ]

  # Public subnets for ALB and NAT Gateway
  public_subnet_cidrs = [
    "10.0.1.0/24",
    "10.0.2.0/24"
  ]

  # Private subnets for EC2 application servers
  app_subnet_cidrs = [
    "10.0.11.0/24",
    "10.0.12.0/24"
  ]

  # Private subnets for RDS database
  db_subnet_cidrs = [
    "10.0.21.0/24",
    "10.0.22.0/24"
  ]
}


module "security_groups" {
  source = "./modules/security-groups"

  # Receive VPC ID from VPC module
  vpc_id = module.vpc.vpc_id
}



module "alb" {
  source = "./modules/alb"

  # Receive VPC ID and public subnet IDs
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids

  # Receive ALB Security Group ID
  alb_sg_id = module.security_groups.alb_sg_id

  # Ensure networking is configured before creating ALB
  depends_on = [module.vpc]
}


module "ec2" {
  source = "./modules/ec2"

  # EC2 instance type
  instance_type = "t3.micro"

  # Receive Security Group from Security Groups module
  ec2_sg_id = module.security_groups.ec2_sg_id

  # Receive private application subnets
  app_subnet_ids = module.vpc.app_subnet_ids

  # Receive Target Group ARN from ALB module
  target_group_arn = module.alb.target_group_arn

  # Auto Scaling configuration
  min_size         = 2
  desired_capacity = 2
  max_size         = 4

  # Read application installation script and HTML file
  user_data = templatefile(
    "${path.module}/../scripts/install-app.sh",
    {
      app_html_base64 = filebase64("${path.module}/../app/index.html")
    }
  )

  # Ensure networking, ALB and logging are ready
  depends_on = [
    module.vpc,
    module.alb,
    aws_cloudwatch_log_group.app
  ]
}


module "rds" {
  source = "./modules/rds"

  # Receive private database subnets
  db_subnet_ids = module.vpc.db_subnet_ids

  # Receive RDS Security Group ID
  rds_sg_id = module.security_groups.rds_sg_id

  # Database configuration
  db_instance_class = "db.t3.micro"
  db_name           = "projectdb"
  db_username       = "dbadmin"

  # Receive database password from root variable
  db_password = var.db_password
}



# Monitor average CPU utilization of EC2 instances
resource "aws_cloudwatch_metric_alarm" "cpu" {
  alarm_name          = "project-high-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2

  metric_name = "CPUUtilization"
  namespace   = "AWS/EC2"
  period      = 300
  statistic   = "Average"
  threshold   = 80

  alarm_description = "EC2 CPU utilization is above 80 percent"

  # Receive Auto Scaling Group name from EC2 module
  dimensions = {
    AutoScalingGroupName = module.ec2.asg_name
  }

  treat_missing_data = "notBreaching"
}


# Monitor unhealthy EC2 targets registered with ALB
resource "aws_cloudwatch_metric_alarm" "unhealthy" {
  alarm_name          = "project-unhealthy-target"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2

  metric_name = "UnHealthyHostCount"
  namespace   = "AWS/ApplicationELB"
  period      = 60
  statistic   = "Maximum"
  threshold   = 0

  # Receive Load Balancer and Target Group ARN suffixes
  dimensions = {
    LoadBalancer = module.alb.alb_arn_suffix
    TargetGroup  = module.alb.target_group_arn_suffix
  }

  alarm_description  = "Application target is unhealthy"
  treat_missing_data = "notBreaching"
}


# Monitor available storage of RDS database
resource "aws_cloudwatch_metric_alarm" "rds_storage" {
  alarm_name          = "project-low-db-storage"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 2

  metric_name = "FreeStorageSpace"
  namespace   = "AWS/RDS"
  period      = 300
  statistic   = "Average"

  # Trigger alarm when available storage is below 2 GiB
  threshold = 2147483648

  # Receive database identifier from RDS module
  dimensions = {
    DBInstanceIdentifier = module.rds.db_instance_identifier
  }

  alarm_description  = "RDS free storage is below 2 GiB"
  treat_missing_data = "notBreaching"
}


# Store Apache access logs and error logs
resource "aws_cloudwatch_log_group" "app" {
  name = "/aws/ec2/project-app"

  # Automatically delete logs after seven days
  retention_in_days = 7

  tags = {
    Name = "project-app-logs"
  }
}