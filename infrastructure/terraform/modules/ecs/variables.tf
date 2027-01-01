
variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "api_image" {
  description = "Full ECR image URI and tag for the API"
  type        = string
}

variable "frontend_image" {
  description = "Full ECR image URI and tag for the frontend"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private application subnet IDs"
  type        = list(string)
}

variable "security_group_id" {
  description = "Security group ID for ECS tasks"
  type        = string
}

variable "api_target_group_arn" {
  description = "ALB target group ARN for the API"
  type        = string
}

variable "frontend_target_group_arn" {
  description = "ALB target group ARN for the frontend"
  type        = string
}

variable "aws_region" {
  description = "AWS region where ECS resources are deployed"
  type        = string
}

variable "rds_master_secret_arn" {
  description = "ARN of the RDS-managed master credentials secret"
  type        = string
}

variable "application_secret_arn" {
  description = "ARN of the application database credentials secret"
  type        = string
}

variable "db_host" {
  description = "RDS database endpoint"
  type        = string
}

variable "db_port" {
  description = "RDS PostgreSQL port"
  type        = number
  default     = 5432
}

variable "database_name" {
  description = "Application database name"
  type        = string
}

variable "rds_db_resource_id" {
  description = "RDS DB resource ID used for IAM database authentication"
  type        = string
}
