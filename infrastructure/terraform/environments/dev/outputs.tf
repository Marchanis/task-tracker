output "vpc_id" {
  description = "ID of the development VPC"
  value       = module.network.vpc_id
}

output "vpc_cidr" {
  description = "CIDR block of the development VPC"
  value       = module.network.vpc_cidr
}
