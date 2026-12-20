terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {
    bucket       = "aws-production-devops-state-mohdbasam"
    key          = "production/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = "ap-south-1"
}
# Networking module
module "networking" {
  source = "./modules/networking"

  project_name = var.project_name

  vpc_cidr           = var.vpc_cidr
  availability_zones = var.availability_zones

  public_subnet_1_cidr = var.public_subnet_1_cidr
  public_subnet_2_cidr = var.public_subnet_2_cidr

  private_app_subnet_1_cidr = var.private_app_subnet_1_cidr
  private_app_subnet_2_cidr = var.private_app_subnet_2_cidr

  private_db_subnet_1_cidr = var.private_db_subnet_1_cidr
  private_db_subnet_2_cidr = var.private_db_subnet_2_cidr
}
# Security module
module "security" {
  source = "./modules/security"

  project_name = var.project_name
  vpc_id       = module.networking.vpc_id

  app_port = 80
  db_port  = 3306
}
# Application Load Balancer module
module "alb" {
  source = "./modules/alb"

  project_name = var.project_name
  vpc_id       = module.networking.vpc_id

  public_subnet_ids     = module.networking.public_subnet_ids
  alb_security_group_id = module.security.alb_security_group_id

  app_port = 80
}
module "ec2" {
  source = "./modules/ec2"

  project_name = var.project_name

  private_app_subnet_ids = module.networking.private_app_subnet_ids

  app_security_group_id = module.security.app_security_group_id

  target_group_arn = module.alb.target_group_arn

  instance_type    = "t3.micro"
  min_size         = 1
  desired_capacity = 1
  max_size         = 2

  db_secret_arn = module.rds.db_secret_arn
}

module "rds" {
  source = "./modules/rds"

  project_name = var.project_name

  private_db_subnet_ids = module.networking.private_db_subnet_ids

  db_security_group_id = module.security.db_security_group_id
}
