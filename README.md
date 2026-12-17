# AWS Three-Tier Order Management System

A three-tier order management application designed for AWS deployment with containerization, Infrastructure as Code, CI/CD automation, security scanning, and cloud monitoring.

## Architecture

The target architecture separates the application into three tiers:

1. **Presentation tier:** Application Load Balancer receives HTTP/HTTPS traffic and routes requests to the application service.
2. **Application tier:** A Python Flask application is packaged with Docker and deployed as an Amazon ECS service using AWS Fargate.
3. **Database tier:** Amazon RDS for MySQL stores order data in private database subnets.

Supporting AWS services provide container image storage, object storage, serverless processing, networking, identity management, and monitoring.

### Architecture Diagram

![AWS Three-Tier Order Management System Architecture](aws-three-tier-architecture.png)

## Technology Stack

### AWS Services

| Service | Responsibility |
|---|---|
| Amazon VPC | Isolated networking for the application |
| Public and private subnets | Separate internet-facing and private resources |
| Internet Gateway | Internet connectivity for public subnets |
| NAT Gateway | Outbound internet access from private subnets |
| Application Load Balancer | Routes incoming application traffic |
| Amazon ECS | Manages the container service |
| AWS Fargate | Runs containers without managing EC2 hosts |
| Amazon ECR | Stores Docker container images |
| Amazon RDS for MySQL | Relational database for orders |
| Amazon S3 | Stores order-related documents and objects |
| AWS Lambda | Runs event-driven order-processing tasks |
| AWS IAM | Controls service and deployment permissions |
| Amazon CloudWatch | Collects logs, metrics, and alarms |

### DevOps and Application Tools

| Tool | Responsibility |
|---|---|
| Python Flask | Order management API |
| Docker | Application containerization |
| Terraform | Infrastructure as Code |
| Git and GitHub | Version control and source hosting |
| GitHub Actions | CI/CD automation |
| Trivy | Container vulnerability scanning |
| SonarCloud | Static code analysis and quality checks |
| Nginx | Reverse proxy in front of the Flask API |
| Linux | Development and operational environment |

## Application Capabilities

The Flask API provides endpoints to create, list, retrieve, and update orders. MySQL stores structured order records. Nginx acts as a reverse proxy in the local Docker Compose environment. S3 and Lambda are reserved for document storage and event-driven order-processing integration in the AWS deployment.

## Network Design

The VPC is designed across two Availability Zones for resilience:

- Public subnets contain the Application Load Balancer.
- Private application subnets contain ECS Fargate tasks.
- Private database subnets contain the RDS MySQL database.
- Security groups restrict communication between the load balancer, application, and database tiers.
- NAT Gateway provides outbound connectivity from private application subnets when needed.

## Infrastructure as Code

Terraform is organized into reusable modules for:

- VPC, subnets, route tables, Internet Gateway, and NAT Gateway
- Security groups
- Application Load Balancer and target groups
- ECR repositories
- ECS cluster, task definition, and service
- RDS MySQL and subnet groups
- S3 buckets
- IAM roles and policies
- CloudWatch log groups and alarms

## CI/CD Workflow

The planned GitHub Actions workflow is:

1. Trigger on a push or pull request.
2. Install dependencies and run application tests.
3. Run SonarCloud analysis.
4. Build the Docker image.
5. Scan the image with Trivy.
6. Authenticate to AWS using GitHub OIDC and an IAM role.
7. Push the image to Amazon ECR.
8. Register an updated ECS task definition and deploy the service.
9. Verify deployment using ECS service health and load balancer target health.

## Monitoring and Security

- CloudWatch logs for application/container output.
- CloudWatch metrics and alarms for infrastructure monitoring.
- IAM task roles with least-privilege access to AWS resources.
- GitHub Actions OIDC for short-lived AWS deployment credentials.
- Security groups to restrict tier-to-tier traffic.
- Trivy image scanning and SonarCloud code analysis in CI.

## Repository Structure

```text
aws-order-management-system/
├── application/
│   ├── app.py
│   ├── database.py
│   ├── requirements.txt
│   ├── Dockerfile
│   ├── routes/
│   ├── models/
│   └── tests/
├── terraform/
│   ├── modules/
│   │   ├── vpc/
│   │   ├── alb/
│   │   ├── ecr/
│   │   ├── ecs/
│   │   ├── rds/
│   │   ├── s3/
│   │   └── iam/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── providers.tf
├── .github/
│   └── workflows/
│       ├── ci.yml
│       └── deploy.yml
├── aws-three-tier-architecture.png
├── docker-compose.yml
├── .gitignore
└── README.md
```

## Project Roadmap

- [x] Implement Flask order management API and automated tests.
- [x] Add Dockerfile and verify the application with MySQL using Docker Compose locally.\n- [ ] Add Nginx reverse proxy and validate HTTP routing.
- [ ] Provision AWS infrastructure using Terraform.
- [ ] Deploy the application to ECS Fargate behind an Application Load Balancer.
- [ ] Integrate RDS MySQL, S3, and Lambda.
- [ ] Configure GitHub Actions CI/CD with OIDC authentication.
- [ ] Add SonarCloud and Trivy pipeline checks.
- [ ] Configure CloudWatch logs, metrics, and alarms.
- [ ] Perform end-to-end tests and document deployment results.

## Author

**Shubham Sharma**

GitHub: [iamshubham2001](https://github.com/iamshubham2001)
