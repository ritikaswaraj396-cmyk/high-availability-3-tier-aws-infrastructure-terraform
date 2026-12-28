# 1. Create Application Load Balancer
# Distributes incoming traffic across application servers.
resource "aws_lb" "alb" {
  name               = "project-alb"
  internal           = false
  load_balancer_type = "application"

  # Attach ALB Security Group
  security_groups = [var.alb_sg_id]

  # Deploy ALB across two public subnets
  subnets = var.public_subnet_ids

  tags = {
    Name = "project-alb"
  }
}


# 2. Create Target Group
# Registers application servers as targets.
resource "aws_lb_target_group" "app" {
  name        = "project-target-group"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "instance"

  # Monitor application server health
  health_check {
    path                = "/"
    protocol            = "HTTP"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = "200"
  }

  tags = {
    Name = "project-target-group"
  }
}


# 3. Create ALB Listener
# Receives HTTP requests and forwards them to the Target Group.
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.alb.arn
  port              = 80
  protocol          = "HTTP"

  # Forward incoming requests to application servers
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}