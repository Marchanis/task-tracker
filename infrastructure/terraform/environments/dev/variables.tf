variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "task-tracker"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "api_image" {
  description = "Full ECR image URI and tag for the API"
  type        = string
}

variable "frontend_image" {
  description = "Full ECR image URI and tag for the frontend"
  type        = string
}

variable "aws_region" {
  description = "AWS region where resources are deployed"
  type        = string
  default     = "us-east-1"
}

variable "rds_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "database_name" {
  description = "Application database name"
  type        = string
  default     = "task_tracker"
}

variable "master_username" {
  description = "RDS master database username"
  type        = string
  default     = "tasktracker_admin"
}
