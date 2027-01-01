data "aws_iam_policy_document" "terraform_plan_ec2" {
  statement {
    effect = "Allow"

    actions = [
      "ec2:DescribeVpcs",
      "ec2:DescribeVpcAttribute",
      "ec2:DescribeSubnets",
      "ec2:DescribeRouteTables",
      "ec2:DescribeInternetGateways",
      "ec2:DescribeSecurityGroups",
      "ec2:DescribeAvailabilityZones",
      "ec2:DescribeTags"
    ]

    resources = ["*"]
  }
}

data "aws_iam_policy_document" "terraform_apply_ec2" {
  statement {
    effect = "Allow"

    actions = [
      "ec2:CreateVpc",
      "ec2:DeleteVpc",
      "ec2:ModifyVpcAttribute",
      "ec2:DescribeVpcs",
      "ec2:DescribeVpcAttribute",

      "ec2:CreateSubnet",
      "ec2:DeleteSubnet",
      "ec2:ModifySubnetAttribute",
      "ec2:DescribeSubnets",

      "ec2:CreateInternetGateway",
      "ec2:DeleteInternetGateway",
      "ec2:AttachInternetGateway",
      "ec2:DetachInternetGateway",
      "ec2:DescribeInternetGateways",

      "ec2:CreateRouteTable",
      "ec2:DeleteRouteTable",
      "ec2:AssociateRouteTable",
      "ec2:DisassociateRouteTable",
      "ec2:CreateRoute",
      "ec2:DeleteRoute",
      "ec2:ReplaceRoute",
      "ec2:DescribeRouteTables",

      "ec2:CreateSecurityGroup",
      "ec2:DeleteSecurityGroup",
      "ec2:AuthorizeSecurityGroupIngress",
      "ec2:AuthorizeSecurityGroupEgress",
      "ec2:RevokeSecurityGroupIngress",
      "ec2:RevokeSecurityGroupEgress",
      "ec2:DescribeSecurityGroups",

      "ec2:DescribeAvailabilityZones",
      "ec2:DescribeTags",
      "ec2:CreateTags",
      "ec2:DeleteTags"
    ]

    resources = ["*"]
  }
}

resource "aws_iam_policy" "terraform_plan_ec2" {
  name   = "task-tracker-terraform-plan-ec2"
  policy = data.aws_iam_policy_document.terraform_plan_ec2.json
}

resource "aws_iam_policy" "terraform_apply_ec2" {
  name   = "task-tracker-terraform-apply-ec2"
  policy = data.aws_iam_policy_document.terraform_apply_ec2.json
}

resource "aws_iam_role_policy_attachment" "terraform_plan_ec2" {
  role       = aws_iam_role.terraform_plan.name
  policy_arn = aws_iam_policy.terraform_plan_ec2.arn
}

resource "aws_iam_role_policy_attachment" "terraform_apply_ec2" {
  role       = aws_iam_role.terraform_apply.name
  policy_arn = aws_iam_policy.terraform_apply_ec2.arn
}



data "aws_iam_policy_document" "terraform_plan_alb" {
  statement {
    effect = "Allow"

    actions = [
      "elasticloadbalancing:DescribeLoadBalancers",
      "elasticloadbalancing:DescribeListeners",
      "elasticloadbalancing:DescribeListenerAttributes",
      "elasticloadbalancing:DescribeRules",
      "elasticloadbalancing:DescribeTargetGroups",
      "elasticloadbalancing:DescribeTargetGroupAttributes",
      "elasticloadbalancing:DescribeTargetHealth",
      "elasticloadbalancing:DescribeTags"
    ]

    resources = ["*"]
  }
}

data "aws_iam_policy_document" "terraform_apply_alb" {
  statement {
    effect = "Allow"

    actions = [
      "elasticloadbalancing:CreateLoadBalancer",
      "elasticloadbalancing:DeleteLoadBalancer",
      "elasticloadbalancing:ModifyLoadBalancerAttributes",
      "elasticloadbalancing:SetSecurityGroups",
      "elasticloadbalancing:SetSubnets",

      "elasticloadbalancing:CreateTargetGroup",
      "elasticloadbalancing:DeleteTargetGroup",
      "elasticloadbalancing:ModifyTargetGroup",
      "elasticloadbalancing:ModifyTargetGroupAttributes",
      "elasticloadbalancing:RegisterTargets",
      "elasticloadbalancing:DeregisterTargets",

      "elasticloadbalancing:CreateListener",
      "elasticloadbalancing:DeleteListener",
      "elasticloadbalancing:ModifyListener",

      "elasticloadbalancing:CreateRule",
      "elasticloadbalancing:DeleteRule",
      "elasticloadbalancing:ModifyRule",

      "elasticloadbalancing:AddTags",
      "elasticloadbalancing:RemoveTags",

      "elasticloadbalancing:DescribeLoadBalancers",
      "elasticloadbalancing:DescribeListeners",
      "elasticloadbalancing:DescribeListenerAttributes",
      "elasticloadbalancing:DescribeRules",
      "elasticloadbalancing:DescribeTargetGroups",
      "elasticloadbalancing:DescribeTargetGroupAttributes",
      "elasticloadbalancing:DescribeTargetHealth",
      "elasticloadbalancing:DescribeTags"
    ]

    resources = ["*"]
  }
}

resource "aws_iam_policy" "terraform_plan_alb" {
  name   = "task-tracker-terraform-plan-alb"
  policy = data.aws_iam_policy_document.terraform_plan_alb.json
}

resource "aws_iam_policy" "terraform_apply_alb" {
  name   = "task-tracker-terraform-apply-alb"
  policy = data.aws_iam_policy_document.terraform_apply_alb.json
}

resource "aws_iam_role_policy_attachment" "terraform_plan_alb" {
  role       = aws_iam_role.terraform_plan.name
  policy_arn = aws_iam_policy.terraform_plan_alb.arn
}

resource "aws_iam_role_policy_attachment" "terraform_apply_alb" {
  role       = aws_iam_role.terraform_apply.name
  policy_arn = aws_iam_policy.terraform_apply_alb.arn
}


data "aws_iam_policy_document" "terraform_plan_ecs" {
  statement {
    effect = "Allow"

    actions = [
      "ecs:DescribeClusters",
      "ecs:DescribeServices",
      "ecs:DescribeTaskDefinition",
      "ecs:DescribeTasks",
      "ecs:ListClusters",
      "ecs:ListServices",
      "ecs:ListTaskDefinitions",
      "ecs:ListTasks",
      "ecs:ListTagsForResource"
    ]

    resources = ["*"]
  }
}

data "aws_iam_policy_document" "terraform_apply_ecs" {
  statement {
    effect = "Allow"

    actions = [
      "ecs:CreateCluster",
      "ecs:DeleteCluster",
      "ecs:UpdateCluster",
      "ecs:PutClusterCapacityProviders",
      "ecs:TagResource",
      "ecs:UntagResource",

      "ecs:RegisterTaskDefinition",
      "ecs:DeregisterTaskDefinition",

      "ecs:CreateService",
      "ecs:UpdateService",
      "ecs:DeleteService",
      "ecs:TagResource",
      "ecs:UntagResource",

      "ecs:DescribeClusters",
      "ecs:DescribeServices",
      "ecs:DescribeTaskDefinition",
      "ecs:DescribeTasks",
      "ecs:ListClusters",
      "ecs:ListServices",
      "ecs:ListTaskDefinitions",
      "ecs:ListTasks",
      "ecs:ListTagsForResource"
    ]

    resources = ["*"]
  }
}

resource "aws_iam_policy" "terraform_plan_ecs" {
  name   = "task-tracker-terraform-plan-ecs"
  policy = data.aws_iam_policy_document.terraform_plan_ecs.json
}

resource "aws_iam_policy" "terraform_apply_ecs" {
  name   = "task-tracker-terraform-apply-ecs"
  policy = data.aws_iam_policy_document.terraform_apply_ecs.json
}

resource "aws_iam_role_policy_attachment" "terraform_plan_ecs" {
  role       = aws_iam_role.terraform_plan.name
  policy_arn = aws_iam_policy.terraform_plan_ecs.arn
}

resource "aws_iam_role_policy_attachment" "terraform_apply_ecs" {
  role       = aws_iam_role.terraform_apply.name
  policy_arn = aws_iam_policy.terraform_apply_ecs.arn
}


data "aws_iam_policy_document" "terraform_plan_rds" {
  statement {
    effect = "Allow"

    actions = [
      "rds:DescribeDBInstances",
      "rds:DescribeDBSubnetGroups",
      "rds:DescribeDBParameterGroups",
      "rds:DescribeDBParameters",
      "rds:ListTagsForResource"
    ]

    resources = ["*"]
  }
}

data "aws_iam_policy_document" "terraform_apply_rds" {
  statement {
    effect = "Allow"

    actions = [
      "rds:CreateDBInstance",
      "rds:DeleteDBInstance",
      "rds:ModifyDBInstance",
      "rds:CreateDBSubnetGroup",
      "rds:DeleteDBSubnetGroup",
      "rds:ModifyDBSubnetGroup",
      "rds:CreateDBParameterGroup",
      "rds:DeleteDBParameterGroup",
      "rds:ModifyDBParameterGroup",
      "rds:AddTagsToResource",
      "rds:RemoveTagsFromResource",
      "rds:DescribeDBInstances",
      "rds:DescribeDBSubnetGroups",
      "rds:DescribeDBParameterGroups",
      "rds:DescribeDBParameters",
      "rds:ListTagsForResource"
    ]

    resources = ["*"]
  }
}

resource "aws_iam_policy" "terraform_plan_rds" {
  name   = "task-tracker-terraform-plan-rds"
  policy = data.aws_iam_policy_document.terraform_plan_rds.json
}

resource "aws_iam_policy" "terraform_apply_rds" {
  name   = "task-tracker-terraform-apply-rds"
  policy = data.aws_iam_policy_document.terraform_apply_rds.json
}

resource "aws_iam_role_policy_attachment" "terraform_plan_rds" {
  role       = aws_iam_role.terraform_plan.name
  policy_arn = aws_iam_policy.terraform_plan_rds.arn
}

resource "aws_iam_role_policy_attachment" "terraform_apply_rds" {
  role       = aws_iam_role.terraform_apply.name
  policy_arn = aws_iam_policy.terraform_apply_rds.arn
}


data "aws_iam_policy_document" "terraform_plan_secrets" {
  statement {
    effect = "Allow"

    actions = [
      "secretsmanager:DescribeSecret",
      "secretsmanager:ListSecrets",
      "secretsmanager:ListSecretVersionIds",
      "secretsmanager:GetResourcePolicy"
    ]

    resources = ["*"]
  }
}

data "aws_iam_policy_document" "terraform_apply_secrets" {
  statement {
    effect = "Allow"

    actions = [
      "secretsmanager:CreateSecret",
      "secretsmanager:DeleteSecret",
      "secretsmanager:PutSecretValue",
      "secretsmanager:UpdateSecret",
      "secretsmanager:DescribeSecret",
      "secretsmanager:ListSecrets",
      "secretsmanager:ListSecretVersionIds",
      "secretsmanager:GetResourcePolicy",
      "secretsmanager:PutResourcePolicy",
      "secretsmanager:DeleteResourcePolicy",
      "secretsmanager:TagResource",
      "secretsmanager:UntagResource"
    ]

    resources = ["*"]
  }
}

resource "aws_iam_policy" "terraform_plan_secrets" {
  name   = "task-tracker-terraform-plan-secrets"
  policy = data.aws_iam_policy_document.terraform_plan_secrets.json
}

resource "aws_iam_policy" "terraform_apply_secrets" {
  name   = "task-tracker-terraform-apply-secrets"
  policy = data.aws_iam_policy_document.terraform_apply_secrets.json
}

resource "aws_iam_role_policy_attachment" "terraform_plan_secrets" {
  role       = aws_iam_role.terraform_plan.name
  policy_arn = aws_iam_policy.terraform_plan_secrets.arn
}

resource "aws_iam_role_policy_attachment" "terraform_apply_secrets" {
  role       = aws_iam_role.terraform_apply.name
  policy_arn = aws_iam_policy.terraform_apply_secrets.arn
}

data "aws_iam_policy_document" "terraform_plan_iam" {
  statement {
    effect = "Allow"

    actions = [
      "iam:GetRole",
      "iam:GetRolePolicy",
      "iam:ListRolePolicies",
      "iam:ListAttachedRolePolicies",
      "iam:ListInstanceProfilesForRole"
    ]

    resources = [
      "arn:aws:iam::*:role/task-tracker-*"
    ]
  }
}


data "aws_iam_policy_document" "terraform_apply_iam" {
  statement {
    sid    = "ManageTaskTrackerRoles"
    effect = "Allow"

    actions = [
      "iam:GetRole",
      "iam:GetRolePolicy",
      "iam:ListRolePolicies",
      "iam:ListAttachedRolePolicies",
      "iam:CreateRole",
      "iam:DeleteRole",
      "iam:UpdateAssumeRolePolicy",
      "iam:AttachRolePolicy",
      "iam:DetachRolePolicy",
      "iam:PutRolePolicy",
      "iam:DeleteRolePolicy",
      "iam:TagRole",
      "iam:UntagRole"
    ]

    resources = [
      "arn:aws:iam::*:role/task-tracker-*"
    ]
  }

  statement {
    sid     = "PassRolesToEcsTasks"
    effect  = "Allow"
    actions = ["iam:PassRole"]
    resources = [
      "arn:aws:iam::889992886230:role/task-tracker-task-execution-role",
      "arn:aws:iam::889992886230:role/task-tracker-task-role",
      "arn:aws:iam::889992886230:role/task-tracker-db-init-role",
      "arn:aws:iam::889992886230:role/task-tracker-frontend-task-role",
    ]

    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"
      values   = ["ecs-tasks.amazonaws.com"]
    }
  }
}


resource "aws_iam_policy" "terraform_plan_iam" {
  name   = "task-tracker-terraform-plan-iam"
  policy = data.aws_iam_policy_document.terraform_plan_iam.json
}

resource "aws_iam_policy" "terraform_apply_iam" {
  name   = "task-tracker-terraform-apply-iam"
  policy = data.aws_iam_policy_document.terraform_apply_iam.json
}

resource "aws_iam_role_policy_attachment" "terraform_plan_iam" {
  role       = aws_iam_role.terraform_plan.name
  policy_arn = aws_iam_policy.terraform_plan_iam.arn
}

resource "aws_iam_role_policy_attachment" "terraform_apply_iam" {
  role       = aws_iam_role.terraform_apply.name
  policy_arn = aws_iam_policy.terraform_apply_iam.arn
}


data "aws_iam_policy_document" "terraform_plan_logs" {
  statement {
    effect = "Allow"

    actions = [
      "logs:DescribeLogGroups",
      "logs:DescribeLogStreams",
      "logs:ListTagsForResource"
    ]

    resources = ["*"]
  }
}

data "aws_iam_policy_document" "terraform_apply_logs" {
  statement {
    effect = "Allow"

    actions = [
      "logs:CreateLogGroup",
      "logs:DeleteLogGroup",
      "logs:PutRetentionPolicy",
      "logs:DeleteRetentionPolicy",
      "logs:TagResource",
      "logs:UntagResource",
      "logs:DescribeLogGroups",
      "logs:DescribeLogStreams",
      "logs:ListTagsForResource"
    ]

    resources = ["*"]
  }
}

resource "aws_iam_policy" "terraform_plan_logs" {
  name   = "task-tracker-terraform-plan-logs"
  policy = data.aws_iam_policy_document.terraform_plan_logs.json
}

resource "aws_iam_policy" "terraform_apply_logs" {
  name   = "task-tracker-terraform-apply-logs"
  policy = data.aws_iam_policy_document.terraform_apply_logs.json
}

resource "aws_iam_role_policy_attachment" "terraform_plan_logs" {
  role       = aws_iam_role.terraform_plan.name
  policy_arn = aws_iam_policy.terraform_plan_logs.arn
}

resource "aws_iam_role_policy_attachment" "terraform_apply_logs" {
  role       = aws_iam_role.terraform_apply.name
  policy_arn = aws_iam_policy.terraform_apply_logs.arn
}


data "aws_iam_policy_document" "terraform_plan_ecr" {
  statement {
    effect = "Allow"

    actions = [
      "ecr:DescribeRepositories",
      "ecr:ListTagsForResource",
      "ecr:GetLifecyclePolicy",
      "ecr:DescribeLifecyclePolicy"
    ]

    resources = ["*"]
  }
}

data "aws_iam_policy_document" "terraform_apply_ecr" {
  statement {
    effect = "Allow"

    actions = [
      "ecr:CreateRepository",
      "ecr:DeleteRepository",
      "ecr:PutLifecyclePolicy",
      "ecr:DeleteLifecyclePolicy",
      "ecr:TagResource",
      "ecr:UntagResource",
      "ecr:DescribeRepositories",
      "ecr:ListTagsForResource",
      "ecr:GetLifecyclePolicy",
      "ecr:DescribeLifecyclePolicy"
    ]

    resources = ["*"]
  }
}

resource "aws_iam_policy" "terraform_plan_ecr" {
  name   = "task-tracker-terraform-plan-ecr"
  policy = data.aws_iam_policy_document.terraform_plan_ecr.json
}

resource "aws_iam_policy" "terraform_apply_ecr" {
  name   = "task-tracker-terraform-apply-ecr"
  policy = data.aws_iam_policy_document.terraform_apply_ecr.json
}

resource "aws_iam_role_policy_attachment" "terraform_plan_ecr" {
  role       = aws_iam_role.terraform_plan.name
  policy_arn = aws_iam_policy.terraform_plan_ecr.arn
}

resource "aws_iam_role_policy_attachment" "terraform_apply_ecr" {
  role       = aws_iam_role.terraform_apply.name
  policy_arn = aws_iam_policy.terraform_apply_ecr.arn
}
