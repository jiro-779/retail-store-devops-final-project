locals {
  service_environment = {
    ui = {
      RETAIL_UI_ENDPOINTS_CATALOG  = "http://catalog.retail.local:8080"
      RETAIL_UI_ENDPOINTS_CARTS    = "http://cart.retail.local:8080"
      RETAIL_UI_ENDPOINTS_CHECKOUT = "http://checkout.retail.local:8080"
      RETAIL_UI_ENDPOINTS_ORDERS   = "http://orders.retail.local:8080"
      RETAIL_UI_SEARCH_ENABLED     = "false"
    }

    cart = {
      RETAIL_CART_PERSISTENCE_PROVIDER              = "dynamodb"
      RETAIL_CART_PERSISTENCE_DYNAMODB_TABLE_NAME   = aws_dynamodb_table.carts.name
      RETAIL_CART_PERSISTENCE_DYNAMODB_CREATE_TABLE = "false"
    }

    catalog = {
      RETAIL_CATALOG_PERSISTENCE_PROVIDER = "mysql"
      RETAIL_CATALOG_PERSISTENCE_ENDPOINT = aws_db_instance.catalog.endpoint
      RETAIL_CATALOG_PERSISTENCE_DB_NAME  = aws_db_instance.catalog.db_name
      RETAIL_CATALOG_PERSISTENCE_USER     = aws_db_instance.catalog.username
      RETAIL_CATALOG_SEARCH_ENABLED       = "false"
      GIN_MODE                            = "release"
      RETAIL_CATALOG_PERSISTENCE_TLS = "true"
    }

    checkout = {
      RETAIL_CHECKOUT_PERSISTENCE_PROVIDER  = "redis"
      RETAIL_CHECKOUT_PERSISTENCE_REDIS_URL = "redis://${aws_elasticache_cluster.checkout.cache_nodes[0].address}:6379"
      RETAIL_CHECKOUT_ENDPOINTS_ORDERS      = "http://orders.retail.local:8080"
    }

    orders = {
      RETAIL_ORDERS_MESSAGING_PROVIDER           = "rabbitmq"
      RETAIL_ORDERS_PERSISTENCE_PROVIDER         = "postgres"
      RETAIL_ORDERS_PERSISTENCE_NAME             = aws_db_instance.orders.db_name
      RETAIL_ORDERS_PERSISTENCE_ENDPOINT         = aws_db_instance.orders.endpoint
      RETAIL_ORDERS_PERSISTENCE_USERNAME         = aws_db_instance.orders.username
      RETAIL_ORDERS_MESSAGING_RABBITMQ_ADDRESSES = aws_mq_broker.orders.instances[0].endpoints[0]
      RETAIL_ORDERS_MESSAGING_RABBITMQ_USERNAME  = "retailadmin"
    }
  }

  service_secrets = {
    ui       = {}
    cart     = {}
    checkout = {}

    catalog = {
      RETAIL_CATALOG_PERSISTENCE_PASSWORD = "${aws_db_instance.catalog.master_user_secret[0].secret_arn}:password::"
    }

    orders = {
      RETAIL_ORDERS_PERSISTENCE_PASSWORD        = "${aws_db_instance.orders.master_user_secret[0].secret_arn}:password::"
      RETAIL_ORDERS_MESSAGING_RABBITMQ_PASSWORD = "${aws_secretsmanager_secret.rabbitmq.arn}:password::"
    }
  }

  health_paths = {
    ui       = "/actuator/health"
    cart     = "/actuator/health"
    catalog  = "/health"
    checkout = "/health"
    orders   = "/actuator/health"
  }
}