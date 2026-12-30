resource "aws_iam_policy" "github_ecr_push" {
  name        = "task-tracker-github-ecr-push"
  description = "Allow GitHub Actions to push Task Tracker images to ECR"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "ECRAuthorization"
        Effect = "Allow"

        Action = [
          "ecr:GetAuthorizationToken"
        ]

        Resource = "*"
      },
      {
        Sid    = "ECRPushImages"
        Effect = "Allow"

        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:InitiateLayerUpload",
          "ecr:UploadLayerPart",
          "ecr:CompleteLayerUpload",
          "ecr:PutImage",
          "ecr:BatchGetImage",
        ]

        Resource = [
          "arn:aws:ecr:us-east-1:889992886230:repository/task-tracker-api",
          "arn:aws:ecr:us-east-1:889992886230:repository/task-tracker-frontend"
        ]
      }
    ]
  })

  tags = {
    Project   = "task-tracker"
    ManagedBy = "Terraform"
  }

}

resource "aws_iam_role_policy_attachment" "github_ecr_push" {
  role       = aws_iam_role.github_actions.name
  policy_arn = aws_iam_policy.github_ecr_push.arn
}