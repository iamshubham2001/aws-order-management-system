data "aws_caller_identity" "current" {}

locals {
  name        = "${var.project_name}-${var.environment}"
  bucket_name = "${local.name}-${data.aws_caller_identity.current.account_id}-${var.aws_region}"
}

module "network" {
  source = "./modules/network"

  name                      = local.name
  vpc_cidr                  = var.vpc_cidr
  availability_zones        = var.availability_zones
  public_subnet_cidrs       = var.public_subnet_cidrs
  private_app_subnet_cidrs  = var.private_app_subnet_cidrs
  private_db_subnet_cidrs   = var.private_db_subnet_cidrs
  enable_nat_gateway        = var.enable_nat_gateway
}

module "security" {
  source = "./modules/security"

  name           = local.name
  vpc_id         = module.network.vpc_id
  container_port = var.container_port
}

module "database" {
  source = "./modules/rds"

  name              = local.name
  subnet_ids        = module.network.private_db_subnet_ids
  security_group_id = module.security.database_security_group_id
  db_name           = var.db_name
  db_username       = var.db_username
  db_password       = var.db_password
  instance_class    = var.db_instance_class
  allocated_storage = var.db_allocated_storage
  multi_az          = var.db_multi_az
}

module "storage" {
  source = "./modules/storage"

  bucket_name = local.bucket_name
}

module "ecr" {
  source = "./modules/ecr"

  repository_name = "${local.name}-api"
}

module "alb" {
  source = "./modules/alb"

  name              = local.name
  vpc_id            = module.network.vpc_id
  public_subnet_ids = module.network.public_subnet_ids
  security_group_id = module.security.alb_security_group_id
  target_port       = var.container_port
}

resource "aws_ssm_parameter" "database_url" {
  name        = "/${local.name}/database-url"
  description = "Database connection URL consumed by the ECS task."
  type        = "SecureString"
  value       = "mysql+pymysql://${urlencode(var.db_username)}:${urlencode(var.db_password)}@${module.database.address}:${module.database.port}/${var.db_name}"

  tags = {
    Name = "${local.name}-database-url"
  }
}

module "iam" {
  source = "./modules/iam"

  name                        = local.name
  bucket_arn                  = module.storage.bucket_arn
  database_url_parameter_arn  = aws_ssm_parameter.database_url.arn
  aws_region                  = var.aws_region
}

module "ecs" {
  source = "./modules/ecs"

  name                       = local.name
  image                      = "${module.ecr.repository_url}:${var.image_tag}"
  container_port             = var.container_port
  private_subnet_ids         = module.network.private_app_subnet_ids
  security_group_id          = module.security.app_security_group_id
  target_group_arn           = module.alb.target_group_arn
  execution_role_arn         = module.iam.ecs_execution_role_arn
  task_role_arn              = module.iam.ecs_task_role_arn
  database_url_parameter_arn = aws_ssm_parameter.database_url.arn
  database_host              = module.database.address
  database_name              = var.db_name
  s3_bucket_name             = module.storage.bucket_name
  desired_count              = var.app_desired_count
  task_cpu                   = var.task_cpu
  task_memory                = var.task_memory
}

module "order_processor" {
  source = "./modules/lambda"

  function_name = "${local.name}-order-processor"
  role_arn      = module.iam.lambda_role_arn
  bucket_name   = module.storage.bucket_name
  bucket_arn    = module.storage.bucket_arn
  api_base_url  = "http://${module.alb.dns_name}"
}

module "monitoring" {
  source = "./modules/monitoring"

  name             = local.name
  ecs_cluster_name = module.ecs.cluster_name
  ecs_service_name = module.ecs.service_name
  db_instance_id   = module.database.db_instance_id
  alb_arn_suffix   = module.alb.load_balancer_arn_suffix
}
