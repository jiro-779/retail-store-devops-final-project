resource "random_password" "rabbitmq" {
  length  = 24
  special = false
}

resource "aws_mq_broker" "orders" {
  broker_name        = "retail-rabbitmq"
  engine_type        = "RabbitMQ"
  engine_version     = "3.13"
  host_instance_type = "mq.t3.micro"
  deployment_mode    = "SINGLE_INSTANCE"

  subnet_ids          = [aws_subnet.private_db[0].id]
  security_groups     = [aws_security_group.database.id]
  publicly_accessible = false

  auto_minor_version_upgrade = true

  user {
    username = "retailadmin"
    password = random_password.rabbitmq.result
  }
}

resource "aws_secretsmanager_secret" "rabbitmq" {
  name = "retail/rabbitmq"
}

resource "aws_secretsmanager_secret_version" "rabbitmq" {
  secret_id = aws_secretsmanager_secret.rabbitmq.id

  secret_string = jsonencode({
    username = "retailadmin"
    password = random_password.rabbitmq.result
  })
}

resource "aws_vpc_security_group_ingress_rule" "rabbitmq" {
  security_group_id            = aws_security_group.database.id
  referenced_security_group_id = aws_security_group.ecs.id
  from_port                    = 5671
  to_port                      = 5671
  ip_protocol                  = "tcp"
}