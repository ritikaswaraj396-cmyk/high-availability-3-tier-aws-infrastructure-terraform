# 1. Fetch the latest Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}


# 2. Create IAM Role for EC2
# Allows EC2 instances to access AWS services.
resource "aws_iam_role" "ec2_role" {
  name = "project-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"

        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name = "project-ec2-role"
  }
}


# 3. Attach CloudWatch Agent Policy
# Allows EC2 to send application logs to CloudWatch.
resource "aws_iam_role_policy_attachment" "cloudwatch" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}


# 4. Attach Systems Manager Policy
# Allows connection to private EC2 without SSH.
resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}


# 5. Create IAM Instance Profile
# Attaches the IAM role to EC2 instances.
resource "aws_iam_instance_profile" "ec2_profile" {
  name = "project-ec2-profile"
  role = aws_iam_role.ec2_role.name
}


# 6. Create EC2 Launch Template
# Defines the configuration for application servers.
resource "aws_launch_template" "app" {
  name_prefix   = "project-app-"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type

  # Attach EC2 Security Group
  vpc_security_group_ids = [var.ec2_sg_id]

  # Attach IAM Instance Profile
  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_profile.name
  }

  # Execute application installation script
  user_data = base64encode(var.user_data)

  # Require IMDSv2 for improved security
  metadata_options {
    http_tokens = "required"
  }

  # Add tags to launched EC2 instances
  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "project-app-server"
    }
  }

  # Ensure IAM policies are attached first
  depends_on = [
    aws_iam_role_policy_attachment.cloudwatch,
    aws_iam_role_policy_attachment.ssm
  ]
}


# 7. Create Auto Scaling Group
# Maintains application servers across private subnets.
resource "aws_autoscaling_group" "app" {
  name = "project-asg"

  min_size         = var.min_size
  desired_capacity = var.desired_capacity
  max_size         = var.max_size

  # Launch EC2 instances in private application subnets
  vpc_zone_identifier = var.app_subnet_ids

  # Register EC2 instances with ALB Target Group
  target_group_arns = [var.target_group_arn]

  # Use Load Balancer health checks
  health_check_type         = "ELB"
  health_check_grace_period = 300

  # Use the EC2 Launch Template
  launch_template {
    id      = aws_launch_template.app.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "project-app-server"
    propagate_at_launch = true
  }
}


# 8. Create Auto Scaling Policy
# Automatically adjusts EC2 capacity based on CPU usage.
resource "aws_autoscaling_policy" "cpu" {
  name                   = "project-cpu-scaling"
  autoscaling_group_name = aws_autoscaling_group.app.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {

    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }

    # Maintain average CPU utilization around 50%
    target_value = 50.0
  }
}