resource "aws_elasticache_subnet_group" "main" {
  name       = "retail-redis-subnets"
  subnet_ids = aws_subnet.private_db[*].id
}

resource "aws_elasticache_cluster" "checkout" {
  cluster_id         = "retail-checkout"
  engine             = "redis"
  node_type          = "cache.t3.micro"
  num_cache_nodes    = 1
  port               = 6379
  subnet_group_name  = aws_elasticache_subnet_group.main.name
  security_group_ids = [aws_security_group.database.id]
}