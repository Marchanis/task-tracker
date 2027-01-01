variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "private_db_subnet_ids" {
  description = "Private subnet IDs for the RDS database"
  type        = list(string)
}

variable "instance_class" {
  description = "RDS instance size"
  type        = string
}

variable "database_name" {
  description = "Initial PostgreSQL database name"
  type        = string
}

variable "master_username" {
  description = "RDS master username"
  type        = string
}

variable "rds_security_group_id" {
  description = "Security group ID assigned to RDS"
  type        = string
}