resource "aws_ecs_service" "services" {
  for_each = aws_ecr_repository.services

  name            = "retail-${each.key}"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.services[each.key].arn

  desired_count = var.desired_count
  launch_type   = "FARGATE"

  platform_version = "LATEST"

  network_configuration {
    subnets          = aws_subnet.private_app[*].id
    security_groups  = [aws_security_group.ecs.id]
    assign_public_ip = false
  }

  service_registries {
    registry_arn = aws_service_discovery_service.services[each.key].arn
  }

  dynamic "load_balancer" {
    for_each = each.key == "ui" ? [1] : []

    content {
      target_group_arn = aws_lb_target_group.ui.arn
      container_name   = each.key
      container_port   = 8080
    }
  }

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  depends_on = [
    aws_lb_listener.http,
    aws_route.private_nat,
    aws_iam_role_policy_attachment.ecs_execution,
    aws_iam_role_policy.secrets,
    aws_iam_role_policy.cart_dynamodb,
    aws_secretsmanager_secret_version.rabbitmq
  ]
}