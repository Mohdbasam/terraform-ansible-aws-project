output "db_endpoint" {
  description = "RDS database endpoint"
  value       = aws_db_instance.mysql.endpoint
}

output "db_address" {
  description = "RDS database address"
  value       = aws_db_instance.mysql.address
}

output "db_port" {
  description = "RDS database port"
  value       = aws_db_instance.mysql.port
}

output "db_secret_arn" {
  description = "Secrets Manager ARN for RDS master credentials"
  value       = aws_db_instance.mysql.master_user_secret[0].secret_arn
}
