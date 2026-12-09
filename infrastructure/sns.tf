resource "aws_sns_topic" "monitoring" {
  name = "retail-monitoring-alerts"

  tags = {
    Project = "retail-store"
  }
}

variable "monitoring_email" {
  description = "Email address for monitoring alerts"
  type        = string
  default     = ""
}

resource "aws_sns_topic_subscription" "email" {
  count = var.monitoring_email != "" ? 1 : 0

  topic_arn = aws_sns_topic.monitoring.arn
  protocol  = "email"
  endpoint  = var.monitoring_email
}
resource "aws_sns_topic_policy" "monitoring" {
  arn = aws_sns_topic.monitoring.arn

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowCloudWatchPublish"
        Effect = "Allow"

        Principal = {
          Service = "cloudwatch.amazonaws.com"
        }

        Action   = "sns:Publish"
        Resource = aws_sns_topic.monitoring.arn

        Condition = {
          StringEquals = {
            "aws:SourceAccount" = "106552501462"
          }
          ArnLike = {
            "aws:SourceArn" = "arn:aws:cloudwatch:eu-north-1:106552501462:alarm:retail-*"
          }
        }
      }
    ]
  })
}