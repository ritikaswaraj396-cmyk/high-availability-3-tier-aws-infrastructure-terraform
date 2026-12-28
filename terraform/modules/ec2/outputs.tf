# Return Auto Scaling Group name
output "asg_name" {
  value = aws_autoscaling_group.app.name
}


# Return Launch Template ID
output "launch_template_id" {
  value = aws_launch_template.app.id
}


# Return EC2 IAM Role name
output "iam_role_name" {
  value = aws_iam_role.ec2_role.name
}


# Return AMI ID
output "ami_id" {
  value = data.aws_ami.amazon_linux.id
}