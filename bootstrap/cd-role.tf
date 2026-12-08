resource "aws_iam_role" "github_deploy" {
  name        = "retail-github-deploy"
  description = "ff"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Principal = {
        Federated = data.aws_iam_openid_connect_provider.github.arn
      }

      Action = "sts:AssumeRoleWithWebIdentity"

      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          "token.actions.githubusercontent.com:sub" = "repo:jiro-779@307568583/retail-store-devops-final-project@1477096864:environment:production"
        }
      }
    }]
  })
}