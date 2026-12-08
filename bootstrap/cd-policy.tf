resource "aws_iam_role_policy" "github_cd" {
  name   = "RetailDeploymentAccess"
  role   = aws_iam_role.github_deploy.name
  policy = file("${path.module}/cd-policy.json")
}