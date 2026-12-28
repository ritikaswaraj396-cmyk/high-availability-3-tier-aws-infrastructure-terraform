# 1. ALB Security Group
# Allows HTTP traffic from the internet.
resource "aws_security_group" "alb" {
  name        = "alb-sg"
  description = "Allow HTTP traffic from internet"
  vpc_id      = var.vpc_id

  # Allow incoming HTTP traffic
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow all outgoing traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "alb-sg"
  }
}


# 2. EC2 Security Group
# Allows HTTP traffic only from the ALB Security Group.
resource "aws_security_group" "ec2" {
  name        = "ec2-sg"
  description = "Allow HTTP traffic from ALB"
  vpc_id      = var.vpc_id

  # Allow incoming traffic from ALB
  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  # Allow outgoing traffic for updates and AWS services
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "ec2-sg"
  }
}


# 3. RDS Security Group
# Allows MySQL connections only from EC2.
resource "aws_security_group" "rds" {
  name        = "rds-sg"
  description = "Allow MySQL traffic from EC2"
  vpc_id      = var.vpc_id

  # Allow incoming MySQL traffic from EC2
  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.ec2.id]
  }

  tags = {
    Name = "rds-sg"
  }
}