output "autoscaling_group_name" {
  description = "Name of the application Auto Scaling Group"
  value       = aws_autoscaling_group.app.name
}

output "launch_template_id" {
  description = "EC2 Launch Template ID"
  value       = aws_launch_template.app.id
}

output "ec2_iam_role_name" {
  description = "IAM role used by EC2"
  value       = aws_iam_role.ec2_role.name
}
