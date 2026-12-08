data "aws_caller_identity" "current" {}

resource "aws_iam_role_policy" "github_ci" {
  name = "RetailPipelineAccess"
  role = aws_iam_role.github_actions.name

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid      = "ECRAuthentication"
        Effect   = "Allow"
        Action   = "ecr:GetAuthorizationToken"
        Resource = "*"
      },
      {
        Sid    = "RetailECRAccess"
        Effect = "Allow"

        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:BatchGetImage",
          "ecr:GetDownloadUrlForLayer",
          "ecr:InitiateLayerUpload",
          "ecr:UploadLayerPart",
          "ecr:CompleteLayerUpload",
          "ecr:PutImage",
          "ecr:DescribeRepositories",
          "ecr:DescribeImages"
        ]

        Resource = [
          for service in ["ui", "cart", "catalog", "checkout", "orders"] :
          "arn:aws:ecr:eu-north-1:${data.aws_caller_identity.current.account_id}:repository/retail-${service}"
        ]
      }
    ]
  })
}