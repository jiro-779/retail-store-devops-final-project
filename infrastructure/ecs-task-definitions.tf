resource "aws_ecs_task_definition" "services" {
  for_each = aws_ecr_repository.services

  family       = "retail-${each.key}"
  skip_destroy = true

  lifecycle {
    create_before_destroy = true
  }
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"

  cpu    = "512"
  memory = "1024"

  execution_role_arn = aws_iam_role.ecs_execution.arn
  task_role_arn      = aws_iam_role.task[each.key].arn

  container_definitions = jsonencode([
    {
      name      = each.key
      image     = "${each.value.repository_url}:${var.image_tag}"
      essential = true

      portMappings = [
        {
          containerPort = 8080
          protocol      = "tcp"
        }
      ]

      environment = [
        for name, value in local.service_environment[each.key] : {
          name  = name
          value = value
        }
      ]

      secrets = [
        for name, value in local.service_secrets[each.key] : {
          name      = name
          valueFrom = value
        }
      ]

      healthCheck = {
        command = [
          "CMD-SHELL",
          "curl -f http://localhost:8080${local.health_paths[each.key]} || exit 1"
        ]

        interval    = 30
        timeout     = 10
        retries     = 3
        startPeriod = 60
      }

      logConfiguration = {
        logDriver = "awslogs"

        options = {
          awslogs-group         = aws_cloudwatch_log_group.services[each.key].name
          awslogs-region        = "eu-north-1"
          awslogs-stream-prefix = each.key
        }
      }
    }
  ])
}