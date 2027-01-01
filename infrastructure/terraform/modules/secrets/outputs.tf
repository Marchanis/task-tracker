output "database_secret_arn" {
  description = "ARN of the application database secret"
  value       = aws_secretsmanager_secret.database.arn
}