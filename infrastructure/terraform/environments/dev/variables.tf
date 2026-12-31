variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "task-tracker"
}

variable "vpc_cidr" {
  description = "CIDR block for the development VPC"
  type        = string
  default     = "10.0.0.0/16"
}