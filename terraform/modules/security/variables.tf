variable "project_name" {
  description = "Project name"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where security groups will be created"
  type        = string
}

variable "app_port" {
  description = "Application listening port"
  type        = number
  default     = 80
}

variable "db_port" {
  description = "Database listening port"
  type        = number
  default     = 3306
}
