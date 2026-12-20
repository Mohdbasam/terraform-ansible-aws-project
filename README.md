# AWS Three-Tier DevOps Project

A hands-on AWS DevOps project demonstrating infrastructure provisioning with Terraform, configuration management with Ansible, and deployment of a Flask application connected to Amazon RDS.

## Architecture

The project follows a three-tier architecture:

1. **Presentation tier:** Internet-facing Application Load Balancer in public subnets.
2. **Application tier:** EC2 instances in private application subnets, managed by an Auto Scaling Group. Nginx acts as the web server and Gunicorn runs the Flask application.
3. **Database tier:** Amazon RDS for MySQL in private database subnets. The database is not publicly accessible.

### AWS infrastructure

- Custom VPC with public, private application, and private database subnets across two Availability Zones.
- Internet Gateway for public subnet connectivity.
- NAT Gateway for outbound internet access from private application subnets.
- Application Load Balancer with health checks.
- EC2 Launch Template and Auto Scaling Group.
- Amazon RDS MySQL database.
- IAM instance role and instance profile.
- AWS Systems Manager Session Manager for instance access.
- AWS Secrets Manager for managed database credentials.
- Amazon S3 for Terraform remote state and Ansible SSM file transfers.
- Security groups restricting traffic between the tiers.

## Technologies

| Area | Technologies |
|---|---|
| Cloud | AWS |
| Infrastructure as Code | Terraform |
| Configuration Management | Ansible |
| Application | Python, Flask |
| Web Server | Nginx |
| Application Server | Gunicorn |
| Database | Amazon RDS, MySQL |
| Security | IAM, Security Groups, Secrets Manager |
| Instance Management | AWS Systems Manager |
| Version Control | Git, GitHub |

## Repository Structure

```text
aws-production-devops-project/
├── ansible/
│   ├── inventory/
│   │   └── hosts.ini.example
│   └── playbooks/
│       ├── configure-webserver.yml
│       └── deploy-application.yml
├── application/
│   ├── app.py
│   ├── requirements.txt
│   ├── static/
│   └── templates/
├── deployment/
│   └── application/
├── terraform/
│   ├── modules/
│   │   ├── alb/
│   │   ├── ec2/
│   │   ├── networking/
│   │   ├── rds/
│   │   └── security/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── .terraform.lock.hcl
├── ansible.cfg
├── .gitignore
└── README.md
```

## Deployment Overview

### 1. Prerequisites

Install and configure:

- AWS CLI
- Terraform
- Ansible
- Python 3
- AWS Session Manager plugin
- An AWS account with permissions to create the required resources

Configure AWS credentials using the AWS CLI:

```bash
aws configure
aws sts get-caller-identity
```

The project uses the AWS Mumbai region (`ap-south-1`).

### 2. Configure Terraform remote state

The Terraform backend uses an S3 bucket with encryption and native state locking.

Create the backend bucket before running Terraform. Update the backend bucket name in `terraform/main.tf` to match your own bucket.

### 3. Provision infrastructure

From the project root:

```bash
terraform -chdir=terraform init
terraform -chdir=terraform validate
terraform -chdir=terraform plan
terraform -chdir=terraform apply
```

Review the plan before applying. Terraform provisions the VPC, networking, security groups, load balancer, EC2 Auto Scaling Group, and RDS resources.

### 4. Configure Ansible inventory

Copy the example inventory:

```bash
cp ansible/inventory/hosts.ini.example ansible/inventory/hosts.ini
```

Replace the placeholder EC2 instance ID and S3 bucket name with your own values.

The inventory uses the `amazon.aws.aws_ssm` connection plugin to connect to EC2 through Systems Manager rather than exposing SSH to the internet.

Install the required Ansible collection if needed:

```bash
ansible-galaxy collection install amazon.aws
```

### 5. Configure the web server

From the project root:

```bash
ansible-playbook ansible/playbooks/configure-webserver.yml
```

### 6. Deploy the application

Retrieve the database details from Terraform outputs:

```bash
DB_SECRET_ARN=$(terraform -chdir=terraform output -raw rds_secret_arn)
DB_ENDPOINT=$(terraform -chdir=terraform output -raw rds_endpoint)
DB_HOST=$(echo "$DB_ENDPOINT" | cut -d: -f1)
DB_PORT=$(echo "$DB_ENDPOINT" | cut -d: -f2)
```

Deploy using Ansible:

```bash
ansible-playbook ansible/playbooks/deploy-application.yml \
  --extra-vars "db_secret_arn=$DB_SECRET_ARN db_host=$DB_HOST db_port=$DB_PORT"
```

The playbook installs application dependencies, configures Gunicorn as a systemd service, initializes the database table, and starts the application.

### 7. Verify the application

Retrieve the ALB DNS name:

```bash
terraform -chdir=terraform output -raw alb_dns_name
```

Open the resulting HTTP address in a browser.

The application health endpoint is:

```text
/health
```

It should return an HTTP 200 response when healthy.

## Security and Design Decisions

- EC2 application instances are deployed in private subnets.
- The database is private and not publicly accessible.
- The application security group accepts application traffic from the ALB security group.
- The database security group accepts MySQL traffic only from the application security group.
- EC2 access is managed through AWS Systems Manager.
- Database credentials are retrieved from AWS Secrets Manager.
- Terraform state is stored remotely in S3 with state locking enabled.
- IMDSv2 is required on EC2 instances.

## Current Project Scope and Limitations

This is a practical learning and portfolio project, not a fully hardened production deployment.

- One NAT Gateway is used to reduce infrastructure cost.
- RDS is configured as Single-AZ.
- The ALB currently uses HTTP; HTTPS and a custom domain are not configured.
- Auto Scaling is configured, but the application is currently demonstrated with a single desired instance.
- Jenkins, Docker, Kubernetes, and automated CI/CD pipelines are outside this project's scope.

## Cost Warning

AWS resources such as NAT Gateway, Application Load Balancer, EC2, RDS, and Elastic IP can incur charges while running.

Review your AWS resources and costs regularly. When finished, clean up resources carefully. Check the RDS deletion and backup settings before destroying infrastructure.

## Learning Outcomes

Through this project, I practised:

- Designing a three-tier AWS network architecture.
- Building reusable Terraform modules.
- Provisioning AWS infrastructure using Infrastructure as Code.
- Configuring private EC2 instances using Ansible over SSM.
- Deploying a Flask application with Nginx and Gunicorn.
- Connecting an application to Amazon RDS MySQL.
- Managing database credentials through Secrets Manager.
- Configuring load balancing and application health checks.
- Using Git and GitHub to manage project source code.
