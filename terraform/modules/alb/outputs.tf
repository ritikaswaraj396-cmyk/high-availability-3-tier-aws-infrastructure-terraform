# Return ALB DNS name
output "alb_dns_name" {
  value = aws_lb.alb.dns_name
}


# Return ALB ARN
output "alb_arn" {
  value = aws_lb.alb.arn
}


# Return Target Group ARN for Auto Scaling Group
output "target_group_arn" {
  value = aws_lb_target_group.app.arn
}


# Return ALB ARN suffix for CloudWatch
output "alb_arn_suffix" {
  value = aws_lb.alb.arn_suffix
}


# Return Target Group ARN suffix for CloudWatch
output "target_group_arn_suffix" {
  value = aws_lb_target_group.app.arn_suffix
}