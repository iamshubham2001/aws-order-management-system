variable "name" { type = string }
variable "vpc_id" { type = string }
variable "public_subnet_ids" { type = list(string) }
variable "security_group_id" { type = string }
variable "target_port" { type = number }

resource "aws_lb" "this" {
  name = substr("${var.name}-alb", 0, 32)
  internal = false
  load_balancer_type = "application"
  security_groups = [var.security_group_id]
  subnets = var.public_subnet_ids
  tags = { Name = "${var.name}-alb" }
}

resource "aws_lb_target_group" "app" {
  name = substr("${var.name}-tg", 0, 32)
  port = var.target_port
  protocol = "HTTP"
  target_type = "ip"
  vpc_id = var.vpc_id

  health_check {
    enabled = true
    path = "/health"
    protocol = "HTTP"
    matcher = "200"
    interval = 30
    timeout = 5
    healthy_threshold = 2
    unhealthy_threshold = 3
  }

  tags = { Name = "${var.name}-tg" }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.this.arn
  port = 80
  protocol = "HTTP"

  default_action {
    type = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}

output "dns_name" { value = aws_lb.this.dns_name }
output "target_group_arn" { value = aws_lb_target_group.app.arn }
output "load_balancer_arn_suffix" { value = aws_lb.this.arn_suffix }
