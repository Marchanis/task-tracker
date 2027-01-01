data "aws_iam_policy_document" "terraform_plan_trust" {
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
      values   = ["repo:Marchanis@118909843/task-tracker@1493864318:environment:dev"]
    }
  }
}

data "aws_iam_policy_document" "terraform_apply_trust" {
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
      values   = ["repo:Marchanis@118909843/task-tracker@1493864318:environment:dev-apply"]
    }
  }
}

resource "aws_iam_role" "terraform_plan" {
  name               = "task-tracker-terraform-plan"
  assume_role_policy = data.aws_iam_policy_document.terraform_plan_trust.json

  tags = {
    Project   = "task-tracker"
    ManagedBy = "Terraform"
  }
}

resource "aws_iam_role" "terraform_apply" {
  name               = "task-tracker-terraform-apply"
  assume_role_policy = data.aws_iam_policy_document.terraform_apply_trust.json

  tags = {
    Project   = "task-tracker"
    ManagedBy = "Terraform"
  }
}
