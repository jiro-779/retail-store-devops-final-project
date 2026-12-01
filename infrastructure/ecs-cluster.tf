resource "aws_ecs_cluster" "main" {
  name = "retail-cluster"
}

resource "aws_cloudwatch_log_group" "services" {
  for_each = aws_ecr_repository.services

  name              = "/ecs/retail-${each.key}"
  retention_in_days = 7
}