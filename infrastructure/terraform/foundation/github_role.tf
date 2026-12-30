data "aws_iam_policy_document" "github_actions_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [data.aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:Marchanis@118909843/task-tracker@1493864318:ref:refs/heads/feat/aws-infrastructure"]
    }
  }
}

resource "aws_iam_role" "github_actions" {
  name                 = "task-tracker-github-actions"
  description          = "IAM role assumed by GitHub Actions through OIDC"
  assume_role_policy   = data.aws_iam_policy_document.github_actions_trust.json
  max_session_duration = 3600

  tags = {
    Project   = "task-tracker"
    ManagedBy = "Terraform"
  }
}