resource "aws_cloudwatch_metric_alarm" "ecs_cpu" {
  for_each = aws_ecs_service.services

  alarm_name          = "retail-${each.key}-high-cpu"
  alarm_description   = "ECS CPU utilization exceeds 80%"
  comparison_operator = "GreaterThanThreshold"

  namespace   = "AWS/ECS"
  metric_name = "CPUUtilization"
  statistic   = "Average"

  period             = 300
  evaluation_periods = 1
  threshold          = 80
  treat_missing_data = "notBreaching"
  alarm_actions      = [aws_sns_topic.monitoring.arn]
  ok_actions         = [aws_sns_topic.monitoring.arn]

  dimensions = {
    ClusterName = "retail-cluster"
    ServiceName = each.value.name
  }
}

resource "aws_cloudwatch_metric_alarm" "ecs_memory" {
  for_each = aws_ecs_service.services

  alarm_name          = "retail-${each.key}-high-memory"
  alarm_description   = "ECS memory utilization exceeds 80%"
  comparison_operator = "GreaterThanThreshold"

  namespace   = "AWS/ECS"
  metric_name = "MemoryUtilization"
  statistic   = "Average"

  period             = 300
  evaluation_periods = 1
  threshold          = 80
  treat_missing_data = "notBreaching"
  alarm_actions      = [aws_sns_topic.monitoring.arn]
  ok_actions         = [aws_sns_topic.monitoring.arn]

  dimensions = {
    ClusterName = "retail-cluster"
    ServiceName = each.value.name
  }
}