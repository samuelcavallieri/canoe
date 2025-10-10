# IAM Role for CodeDeploy Service
resource "aws_iam_role" "codedeploy_service_role" {
  name = "${var.name}-codedeploy-service-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "codedeploy.amazonaws.com"
        }
      }
    ]
  })

  tags = var.tags
}

# IAM Policy for CodeDeploy Service Role
resource "aws_iam_policy" "codedeploy_service_policy" {
  name        = "${var.name}-codedeploy-service-policy"
  description = "Policy for CodeDeploy service role"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ecs:CreateTaskSet",
          "ecs:DeleteTaskSet",
          "ecs:DescribeServices",
          "ecs:UpdateServicePrimaryTaskSet",
          "ecs:DescribeTaskDefinition",
          "ecs:DescribeTaskSets",
          "ecs:ListTasks",
          "ecs:DescribeTasks",
          "ecs:RunTask",
          "ecs:StopTask",
          "ecs:UpdateService"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "elasticloadbalancing:DescribeTargetGroups",
          "elasticloadbalancing:DescribeListeners",
          "elasticloadbalancing:ModifyListener",
          "elasticloadbalancing:DescribeRules",
          "elasticloadbalancing:ModifyRule"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "lambda:InvokeFunction"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "cloudwatch:DescribeAlarms"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "sns:Publish"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "iam:PassRole"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "iam:PassedToService" = "ecs-tasks.amazonaws.com"
          }
        }
      }
    ]
  })

  tags = var.tags
}

# Attach policy to role
resource "aws_iam_role_policy_attachment" "codedeploy_service_policy" {
  role       = aws_iam_role.codedeploy_service_role.name
  policy_arn = aws_iam_policy.codedeploy_service_policy.arn
}

# IAM Role for CodeDeploy Agent (if using EC2 instances)
resource "aws_iam_role" "codedeploy_agent_role" {
  count = var.create_agent_role ? 1 : 0
  name  = "${var.name}-codedeploy-agent-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = var.tags
}

# IAM Policy for CodeDeploy Agent
resource "aws_iam_policy" "codedeploy_agent_policy" {
  count = var.create_agent_role ? 1 : 0
  name  = "${var.name}-codedeploy-agent-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          "arn:aws:s3:::aws-codedeploy-*",
          "arn:aws:s3:::aws-codedeploy-*/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject"
        ]
        Resource = [
          "arn:aws:s3:::${var.artifact_bucket}/*"
        ]
      }
    ]
  })

  tags = var.tags
}

# Attach policy to agent role
resource "aws_iam_role_policy_attachment" "codedeploy_agent_policy" {
  count      = var.create_agent_role ? 1 : 0
  role       = aws_iam_role.codedeploy_agent_role[0].name
  policy_arn = aws_iam_policy.codedeploy_agent_policy[0].arn
}

# Instance profile for CodeDeploy agent
resource "aws_iam_instance_profile" "codedeploy_agent" {
  count = var.create_agent_role ? 1 : 0
  name  = "${var.name}-codedeploy-agent-profile"
  role  = aws_iam_role.codedeploy_agent_role[0].name

  tags = var.tags
}
