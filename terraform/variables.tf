variable "aws_region" {
  description = "AWS region for this deployment."
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Short project identifier."
  type        = string
  default     = "order-management"
}

variable "environment" {
  description = "Deployment environment."
  type        = string
  default     = "dev"
}

variable "availability_zones" {
  description = "Two Availability Zones used by the network."
  type        = list(string)
  default     = ["ap-south-1a", "ap-south-1b"]

  validation {
    condition     = length(var.availability_zones) == 2
    error_message = "Exactly two Availability Zones are required."
  }
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  type    = list(string)
  default = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_app_subnet_cidrs" {
  type    = list(string)
  default = ["10.0.11.0/24", "10.0.12.0/24"]
}

variable "private_db_subnet_cidrs" {
  type    = list(string)
  default = ["10.0.21.0/24", "10.0.22.0/24"]
}

variable "enable_nat_gateway" {
  description = "NAT Gateway is billable while provisioned."
  type        = bool
  default     = false
}

variable "container_port" {
  type    = number
  default = 5000
}

variable "image_tag" {
  type    = string
  default = "latest"
}

variable "app_desired_count" {
  description = "Defaults to zero so ECS does not run billable Fargate tasks."
  type        = number
  default     = 0
}

variable "task_cpu" {
  type    = number
  default = 256
}

variable "task_memory" {
  type    = number
  default = 512
}

variable "db_name" {
  type    = string
  default = "orders"
}

variable "db_username" {
  type    = string
  default = "orderapp"
}

variable "db_password" {
  description = "Supply securely through TF_VAR_db_password or an untracked terraform.tfvars file."
  type        = string
  sensitive   = true
}

variable "db_instance_class" {
  description = "RDS instance charges apply while the DB is provisioned."
  type        = string
  default     = "db.t3.micro"
}

variable "db_allocated_storage" {
  type    = number
  default = 20
}

variable "db_multi_az" {
  description = "Multi-AZ RDS increases cost."
  type        = bool
  default     = false
}
