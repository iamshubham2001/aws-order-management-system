output "vpc_id" {
  description = "VPC identifier."
  value       = module.network.vpc_id
}

output "application_url" {
  description = "Application Load Balancer URL."
  value       = "http://${module.alb.dns_name}"
}

output "ecr_repository_url" {
  description = "ECR repository for the application image."
  value       = module.ecr.repository_url
}

output "ecs_cluster_name" {
  value = module.ecs.cluster_name
}

output "ecs_service_name" {
  value = module.ecs.service_name
}

output "rds_endpoint" {
  description = "Private database endpoint."
  value       = module.database.address
}

output "s3_bucket_name" {
  value = module.storage.bucket_name
}

output "lambda_function_name" {
  value = module.order_processor.function_name
}
