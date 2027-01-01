
data "aws_iam_policy_document" "terraform_plan_state" {
  statement {
    sid    = "ListTerraformStateBucket"
    effect = "Allow"

    actions = ["s3:ListBucket"]

    resources = [
      "arn:aws:s3:::flask-terraform-state-sall"
    ]

    condition {
      test     = "StringLike"
      variable = "s3:prefix"

      values = [
        "task-tracker/dev/terraform.tfstate",
        "task-tracker/dev/terraform.tfstate.tflock"
      ]
    }
  }

  statement {
    sid    = "ReadTerraformState"
    effect = "Allow"

    actions = ["s3:GetObject"]

    resources = [
      "arn:aws:s3:::flask-terraform-state-sall/task-tracker/dev/terraform.tfstate"
    ]
  }

  statement {
    sid    = "ManageTerraformLock"
    effect = "Allow"

    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject"
    ]

    resources = [
      "arn:aws:s3:::flask-terraform-state-sall/task-tracker/dev/terraform.tfstate.tflock"
    ]
  }
}

data "aws_iam_policy_document" "terraform_apply_state" {
  statement {
    sid    = "ListTerraformStateBucket"
    effect = "Allow"

    actions = ["s3:ListBucket"]

    resources = [
      "arn:aws:s3:::flask-terraform-state-sall"
    ]

    condition {
      test     = "StringLike"
      variable = "s3:prefix"

      values = [
        "task-tracker/dev/terraform.tfstate",
        "task-tracker/dev/terraform.tfstate.tflock"
      ]
    }
  }

  statement {
    sid    = "ManageTerraformState"
    effect = "Allow"

    actions = [
      "s3:GetObject",
      "s3:PutObject"
    ]

    resources = [
      "arn:aws:s3:::flask-terraform-state-sall/task-tracker/dev/terraform.tfstate"
    ]
  }

  statement {
    sid    = "ManageTerraformLock"
    effect = "Allow"

    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject"
    ]

    resources = [
      "arn:aws:s3:::flask-terraform-state-sall/task-tracker/dev/terraform.tfstate.tflock"
    ]
  }
}

resource "aws_iam_policy" "terraform_plan_state" {
  name   = "task-tracker-terraform-plan-state"
  policy = data.aws_iam_policy_document.terraform_plan_state.json
}

resource "aws_iam_policy" "terraform_apply_state" {
  name   = "task-tracker-terraform-apply-state"
  policy = data.aws_iam_policy_document.terraform_apply_state.json
}

resource "aws_iam_role_policy_attachment" "terraform_plan_state" {
  role       = aws_iam_role.terraform_plan.name
  policy_arn = aws_iam_policy.terraform_plan_state.arn
}

resource "aws_iam_role_policy_attachment" "terraform_apply_state" {
  role       = aws_iam_role.terraform_apply.name
  policy_arn = aws_iam_policy.terraform_apply_state.arn
}
