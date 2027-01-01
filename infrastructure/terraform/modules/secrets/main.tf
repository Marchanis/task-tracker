resource "aws_secretsmanager_secret" "database" {
  name        = "${var.project_name}/database"
  description = "Database credentials for the Task Tracker application"

  recovery_window_in_days = 7

  tags = {
    Name = "${var.project_name}-database-secret"
  }
}
