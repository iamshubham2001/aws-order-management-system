variable "name" { type = string }
variable "vpc_id" { type = string }
variable "container_port" { type = number }

resource "aws_security_group" "alb" {
  name = "${var.name}-alb-sg"
  description = "Allow HTTP from clients to the public ALB."
  vpc_id = var.vpc_id

  ingress {
    description = "HTTP listener"
    from_port = 80
    to_port = 80
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.name}-alb-sg" }
}

resource "aws_security_group" "app" {
  name = "${var.name}-app-sg"
  description = "Allow Flask traffic only from the ALB."
  vpc_id = var.vpc_id

  ingress {
    description = "Flask traffic from ALB"
    from_port = var.container_port
    to_port = var.container_port
    protocol = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.name}-app-sg" }
}

resource "aws_security_group" "database" {
  name = "${var.name}-database-sg"
  description = "Allow MySQL traffic only from ECS tasks."
  vpc_id = var.vpc_id

  ingress {
    description = "MySQL from ECS application tier"
    from_port = 3306
    to_port = 3306
    protocol = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.name}-database-sg" }
}

output "alb_security_group_id" { value = aws_security_group.alb.id }
output "app_security_group_id" { value = aws_security_group.app.id }
output "database_security_group_id" { value = aws_security_group.database.id }
