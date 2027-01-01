output "db_subnet_group_name" {
  description = "Name of the RDS DB subnet group"
  value       = aws_db_subnet_group.this.name
}

output "db_instance_address" {
  description = "RDS endpoint address"
  value       = aws_db_instance.this.address
}

output "db_instance_port" {
  description = "RDS PostgreSQL port"
  value       = aws_db_instance.this.port
}

output "db_instance_identifier" {
  description = "RDS database identifier"
  value       = aws_db_instance.this.identifier
}

output "db_master_secret_arn" {
  description = "ARN of the RDS-managed master credentials secret"
  value       = aws_db_instance.this.master_user_secret[0].secret_arn
}

output "db_instance_resource_id" {
  description = "Unique AWS resource ID of the RDS instance for IAM authentication"
  value       = aws_db_instance.this.resource_id
}