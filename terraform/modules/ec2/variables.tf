variable "project_name" {
  description = "Project name"
  type        = string
}

variable "private_app_subnet_ids" {
  description = "Private application subnet IDs"
  type        = list(string)
}

variable "app_security_group_id" {
  description = "Application security group ID"
  type        = string
}

variable "target_group_arn" {
  description = "ALB target group ARN"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "min_size" {
  description = "Minimum ASG capacity"
  type        = number
  default     = 1
}

variable "desired_capacity" {
  description = "Desired ASG capacity"
  type        = number
  default     = 1
}

variable "max_size" {
  description = "Maximum ASG capacity"
  type        = number
  default     = 2
}
variable "db_secret_arn" {
  description = "ARN of the RDS credentials secret"
  type        = string
}
