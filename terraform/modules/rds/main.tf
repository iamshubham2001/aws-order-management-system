variable "name" { type = string }
variable "subnet_ids" { type = list(string) }
variable "security_group_id" { type = string }
variable "db_name" { type = string }
variable "db_username" { type = string }

variable "db_password" {
  type = string
  sensitive = true
}

variable "instance_class" { type = string }
variable "allocated_storage" { type = number }
variable "multi_az" { type = bool }

resource "aws_db_subnet_group" "this" {
  name = "${var.name}-db-subnets"
  subnet_ids = var.subnet_ids
  tags = { Name = "${var.name}-db-subnets" }
}

resource "aws_db_instance" "this" {
  identifier = "${var.name}-mysql"
  engine = "mysql"
  instance_class = var.instance_class
  allocated_storage = var.allocated_storage
  max_allocated_storage = 50
  storage_type = "gp3"
  storage_encrypted = true
  db_name = var.db_name
  username = var.db_username
  password = var.db_password
  port = 3306
  db_subnet_group_name = aws_db_subnet_group.this.name
  vpc_security_group_ids = [var.security_group_id]
  publicly_accessible = false
  multi_az = var.multi_az
  backup_retention_period = 1
  auto_minor_version_upgrade = true
  apply_immediately = true
  deletion_protection = false
  skip_final_snapshot = true
  enabled_cloudwatch_logs_exports = ["error", "general", "slowquery"]
  tags = { Name = "${var.name}-mysql" }
}

output "address" { value = aws_db_instance.this.address }
output "port" { value = aws_db_instance.this.port }
output "db_instance_id" { value = aws_db_instance.this.id }
