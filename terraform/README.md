# Terraform Infrastructure

This directory contains modular Terraform configuration for the AWS Three-Tier Order Management System.

## Resources defined

- VPC across two Availability Zones
- Public presentation subnets and private application/database subnets
- Internet Gateway, route tables, and optional NAT Gateway
- Security groups for ALB, ECS tasks, and RDS
- Application Load Balancer and target group
- ECR repository with image scanning and lifecycle policy
- ECS cluster, Fargate task definition, and ECS service
- RDS for MySQL
- Private S3 bucket with encryption, versioning, and public-access blocking
- S3-triggered Lambda order processor
- IAM task and Lambda roles
- SSM SecureString parameter for database connection
- CloudWatch alarms

## Validate without creating AWS resources

Run from this directory:

```bash
terraform fmt -recursive
terraform init
terraform validate
```

These commands format and validate configuration only. They do not provision AWS resources.

## Cost warning

Do not run `terraform apply` unless you intend to provision resources and accept their charges. NAT Gateway, Application Load Balancer, RDS, S3 storage and requests, CloudWatch usage, and running Fargate tasks may incur charges. The ECS desired task count defaults to zero, but other infrastructure resources still incur charges when provisioned.

## Variables

Copy `terraform.tfvars.example` to `terraform.tfvars` and supply a strong database password locally. The real file is excluded by `.gitignore`. Never commit credentials or Terraform state.

## Intended deployment sequence

1. Review AWS pricing for the selected region.
2. Provision infrastructure intentionally using Terraform.
3. Build and push the image to ECR.
4. Set `app_desired_count` to the desired number of tasks.
5. Apply the ECS service update and verify ALB target health.
6. Upload JSON order documents to the S3 `incoming/` prefix to invoke Lambda.
