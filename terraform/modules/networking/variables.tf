variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "availability_zones" {
  description = "Two AWS availability zones"
  type        = list(string)
}

variable "public_subnet_1_cidr" {
  description = "CIDR for public subnet 1"
  type        = string
}

variable "public_subnet_2_cidr" {
  description = "CIDR for public subnet 2"
  type        = string
}

variable "private_app_subnet_1_cidr" {
  description = "CIDR for private application subnet 1"
  type        = string
}

variable "private_app_subnet_2_cidr" {
  description = "CIDR for private application subnet 2"
  type        = string
}

variable "private_db_subnet_1_cidr" {
  description = "CIDR for private database subnet 1"
  type        = string
}

variable "private_db_subnet_2_cidr" {
  description = "CIDR for private database subnet 2"
  type        = string
}
