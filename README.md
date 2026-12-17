# AWS Three-Tier Order Management System

![CI](https://github.com/iamshubham2001/aws-order-management-system/actions/workflows/ci.yml/badge.svg)

A containerized order management API designed around a three-tier AWS architecture. The repository includes a Flask application, local Docker Compose environment, modular Terraform infrastructure, and GitHub Actions automation.

## Architecture

The target AWS architecture separates the system into three tiers:

1. **Presentation tier:** An internet-facing Application Load Balancer receives HTTP traffic and routes requests to the application.
2. **Application tier:** A Python Flask API runs in Docker containers on Amazon ECS using AWS Fargate.
3. **Database tier:** Amazon RDS for MySQL runs in private database subnets and stores order records.

Supporting services include Amazon ECR for container images, Amazon S3 for order documents, AWS Lambda for S3-triggered processing, IAM for access control, and CloudWatch for monitoring.

### Architecture Diagram

![AWS Three-Tier Order Management System Architecture](aws-three-tier-architecture.png)

## Technology Stack

### AWS

| Service | Responsibility |
|---|---|
| Amazon VPC | Isolated networking |
| Public and private subnets | Separate presentation, application, and database tiers |
| Internet Gateway | Internet connectivity for public subnets |
| NAT Gateway | Outbound access for private application subnets |
| Application Load Balancer | Routes incoming application traffic |
| Amazon ECS | Manages the container service |
| AWS Fargate | Runs containers without managing EC2 hosts |
| Amazon ECR | Stores Docker images |
| Amazon RDS for MySQL | Stores structured order data |
| Amazon S3 | Stores order documents |
| AWS Lambda | Processes JSON order files uploaded to S3 |
| AWS IAM | Manages service permissions |
| AWS Systems Manager Parameter Store | Stores the database connection string as SecureString |
| Amazon CloudWatch | Collects logs, metrics, and alarms |

### DevOps and Application Tools

| Tool | Responsibility |
|---|---|
| Python Flask | Order management REST API |
| Docker | Application containerization |
| Docker Compose | Local multi-container development |
| Nginx | Local reverse proxy in front of Flask |
| Terraform | Infrastructure as Code |
| Git and GitHub | Version control and source hosting |
| GitHub Actions | CI checks and manually gated deployment workflow |
| Trivy | Container vulnerability scanning |
| SonarCloud | Optional static code analysis |
| Linux | Development and operational environment |

## Application

The Flask API provides the following endpoints:

| Method | Endpoint | Description |
|---|---|---|
| GET | `/` | Application information |
| GET | `/health` | Application and database health |
| POST | `/api/orders` | Create an order |
| GET | `/api/orders` | List orders |
| GET | `/api/orders/{id}` | Retrieve an order |
| PATCH | `/api/orders/{id}/status` | Update order status |

The application uses SQLAlchemy and MySQL. Automated tests cover health checks, order creation/retrieval, request validation, and status updates.

## Local Development with Docker Compose

The local environment runs three containers:

- **Nginx:** Receives local HTTP requests on port 8080 and proxies them to Flask.
- **Flask API:** Runs the order management REST API.
- **MySQL:** Stores order records in a persistent Docker volume.

Start the environment:

```bash
cp .env.example .env
docker compose up --build -d
```

Check the containers:

```bash
docker compose ps
```

Check the API through Nginx:

```bash
curl http://localhost:8080/health
```

Create a sample order:

```bash
curl -X POST http://localhost:8080/api/orders \
  -H "Content-Type: application/json" \
  -d '{"customer_name":"Shubham","product_name":"Laptop","quantity":2}'
```

Stop the local containers:

```bash
docker compose down
```

The named MySQL volume is retained by `docker compose down`. Use `docker compose down -v` only when you intentionally want to delete local database data.

## Infrastructure as Code

The `terraform/` directory contains reusable modules for:

- VPC, public/private subnets, route tables, Internet Gateway, and optional NAT Gateway
- Security groups separating ALB, ECS application, and database traffic
- Application Load Balancer and target group
- Amazon ECR repository and image lifecycle policy
- ECS cluster, Fargate task definition, and service
- RDS MySQL database in private subnets
- Private S3 bucket with encryption, versioning, and public access blocked
- IAM execution, task, and Lambda roles
- SSM SecureString parameter for the database connection URL
- S3-triggered Lambda order processor
- CloudWatch log group and metric alarms

### Validate Terraform without provisioning AWS resources

Run:

```bash
cd terraform
terraform fmt -recursive
terraform init -backend=false
terraform validate
```

These commands format and validate the configuration; they do not create AWS resources. Do not run `terraform apply` unless you intentionally want to provision the infrastructure and accept the associated costs.

## CI/CD and Security

The GitHub Actions CI workflow is designed to:

1. Install Python dependencies and run pytest.
2. Build the Docker image.
3. Scan the image with Trivy for high and critical vulnerabilities.
4. Initialize and validate the Terraform configuration.

An optional SonarCloud workflow can run when the required repository variables and secret are configured.

A separate deployment workflow uses GitHub OIDC to authenticate to AWS and publish an image to ECR before updating ECS. It is manually triggered and requires an explicit confirmation input. It is not run automatically by a code push.

## Monitoring

The Terraform configuration defines CloudWatch log groups and alarms for:

- ECS service CPU utilization
- RDS CPU utilization
- Application Load Balancer 5xx errors

## Repository Structure

```text
aws-order-management-system/
├── application/
│   ├── app.py
│   ├── requirements.txt
│   ├── Dockerfile
│   └── tests/
│       └── test_api.py
├── nginx/
│   └── default.conf
├── terraform/
│   ├── modules/
│   │   ├── alb/
│   │   ├── ecr/
│   │   ├── ecs/
│   │   ├── iam/
│   │   ├── lambda/
│   │   ├── monitoring/
│   │   ├── network/
│   │   ├── rds/
│   │   ├── security/
│   │   └── storage/
│   ├── main.tf
│   ├── outputs.tf
│   ├── providers.tf
│   ├── variables.tf
│   └── versions.tf
├── .github/
│   └── workflows/
│       ├── ci.yml
│       ├── deploy.yml
│       └── sonarcloud.yml
├── docs/
│   └── GITHUB_OIDC_SETUP.md
├── aws-three-tier-architecture.png
├── docker-compose.yml
├── .env.example
├── .gitignore
└── README.md
```

## Implementation Notes

- The Flask API test suite passed locally (4 tests).
- The Flask API and MySQL were run together using Docker Compose; the database health check and order create/list API calls succeeded.
- Nginx reverse-proxy configuration is included in Docker Compose and the Nginx container was started locally.
- Modular Terraform configuration is included for the three-tier AWS architecture.
- GitHub Actions CI passed the Python tests, Docker image build, Trivy image scan, and Terraform format/init/validate checks.
- The AWS infrastructure has **not** been provisioned. Normal CI runs do not authenticate to AWS or create AWS resources.
- The ECS desired task count defaults to zero and NAT Gateway creation is disabled by default. ALB, RDS, NAT Gateway, S3 usage, ECR storage, CloudWatch usage, and running Fargate tasks can still incur charges if resources are provisioned or used. Do not run `terraform apply` unless you intentionally accept those costs.

## Author

**Shubham Sharma**

GitHub: [iamshubham2001](https://github.com/iamshubham2001)
