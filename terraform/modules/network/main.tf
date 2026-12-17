variable "name" { type = string }
variable "vpc_cidr" { type = string }
variable "availability_zones" { type = list(string) }
variable "public_subnet_cidrs" { type = list(string) }
variable "private_app_subnet_cidrs" { type = list(string) }
variable "private_db_subnet_cidrs" { type = list(string) }
variable "enable_nat_gateway" { type = bool }

resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = { Name = "${var.name}-vpc" }
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id
  tags   = { Name = "${var.name}-igw" }
}

resource "aws_subnet" "public" {
  for_each = toset(var.availability_zones)
  vpc_id = aws_vpc.this.id
  availability_zone = each.key
  cidr_block = var.public_subnet_cidrs[index(var.availability_zones, each.key)]
  map_public_ip_on_launch = true
  tags = { Name = "${var.name}-public-${each.key}", Tier = "presentation" }
}

resource "aws_subnet" "private_app" {
  for_each = toset(var.availability_zones)
  vpc_id = aws_vpc.this.id
  availability_zone = each.key
  cidr_block = var.private_app_subnet_cidrs[index(var.availability_zones, each.key)]
  tags = { Name = "${var.name}-private-app-${each.key}", Tier = "application" }
}

resource "aws_subnet" "private_db" {
  for_each = toset(var.availability_zones)
  vpc_id = aws_vpc.this.id
  availability_zone = each.key
  cidr_block = var.private_db_subnet_cidrs[index(var.availability_zones, each.key)]
  tags = { Name = "${var.name}-private-db-${each.key}", Tier = "database" }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id
  tags = { Name = "${var.name}-public-rt" }
}

resource "aws_route" "public_internet" {
  route_table_id = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id = aws_internet_gateway.this.id
}

resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public
  subnet_id = each.value.id
  route_table_id = aws_route_table.public.id
}

resource "aws_eip" "nat" {
  count = var.enable_nat_gateway ? 1 : 0
  domain = "vpc"
  tags = { Name = "${var.name}-nat-eip" }
}

resource "aws_nat_gateway" "this" {
  count = var.enable_nat_gateway ? 1 : 0
  allocation_id = aws_eip.nat[0].id
  subnet_id = values(aws_subnet.public)[0].id
  depends_on = [aws_internet_gateway.this]
  tags = { Name = "${var.name}-nat" }
}

resource "aws_route_table" "private_app" {
  vpc_id = aws_vpc.this.id
  tags = { Name = "${var.name}-private-app-rt" }
}

resource "aws_route" "private_app_nat" {
  count = var.enable_nat_gateway ? 1 : 0
  route_table_id = aws_route_table.private_app.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id = aws_nat_gateway.this[0].id
}

resource "aws_route_table_association" "private_app" {
  for_each = aws_subnet.private_app
  subnet_id = each.value.id
  route_table_id = aws_route_table.private_app.id
}

resource "aws_route_table" "private_db" {
  vpc_id = aws_vpc.this.id
  tags = { Name = "${var.name}-private-db-rt" }
}

resource "aws_route_table_association" "private_db" {
  for_each = aws_subnet.private_db
  subnet_id = each.value.id
  route_table_id = aws_route_table.private_db.id
}

output "vpc_id" { value = aws_vpc.this.id }
output "public_subnet_ids" { value = [for subnet in aws_subnet.public : subnet.id] }
output "private_app_subnet_ids" { value = [for subnet in aws_subnet.private_app : subnet.id] }
output "private_db_subnet_ids" { value = [for subnet in aws_subnet.private_db : subnet.id] }
