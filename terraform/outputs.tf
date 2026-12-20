output "vpc_id" {
  description = "Project VPC ID"
  value       = module.networking.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.networking.public_subnet_ids
}

output "private_app_subnet_ids" {
  description = "Private application subnet IDs"
  value       = module.networking.private_app_subnet_ids
}

output "private_db_subnet_ids" {
  description = "Private database subnet IDs"
  value       = module.networking.private_db_subnet_ids
}

output "nat_gateway_id" {
  description = "NAT Gateway ID"
  value       = module.networking.nat_gateway_id
}
output "alb_security_group_id" {
  description = "ALB security group ID"
  value       = module.security.alb_security_group_id
}

output "app_security_group_id" {
  description = "Application security group ID"
  value       = module.security.app_security_group_id
}

output "db_security_group_id" {
  description = "Database security group ID"
  value       = module.security.db_security_group_id
}
output "alb_dns_name" {
  description = "Public ALB DNS name"
  value       = module.alb.alb_dns_name
}

output "alb_arn" {
  description = "ALB ARN"
  value       = module.alb.alb_arn
}
output "autoscaling_group_name" {
  value = module.ec2.autoscaling_group_name
}

output "launch_template_id" {
  value = module.ec2.launch_template_id
}

output "ec2_iam_role_name" {
  value = module.ec2.ec2_iam_role_name
}

output "rds_endpoint" {
  description = "MySQL RDS endpoint"
  value       = module.rds.db_endpoint
}

output "rds_secret_arn" {
  description = "RDS master credentials secret ARN"
  value       = module.rds.db_secret_arn
}
