resource "aws_db_subnet_group" "main" {
  name       = "retail-db-subnets"
  subnet_ids = aws_subnet.private_db[*].id
}

resource "aws_db_instance" "catalog" {
  identifier        = "retail-catalog-db"
  engine            = "mariadb"
  instance_class    = "db.t3.micro"
  allocated_storage = 20
  storage_type      = "gp3"

  db_name  = "catalogdb"
  username = "catalog_user"

  manage_master_user_password = true

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.database.id]

  publicly_accessible = false
  storage_encrypted   = true
  multi_az            = false
  skip_final_snapshot = true
}

resource "aws_db_instance" "orders" {
  identifier        = "retail-orders-db"
  engine            = "postgres"
  instance_class    = "db.t3.micro"
  allocated_storage = 20
  storage_type      = "gp3"

  db_name  = "orders"
  username = "orders_user"

  manage_master_user_password = true

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.database.id]

  publicly_accessible = false
  storage_encrypted   = true
  multi_az            = false
  skip_final_snapshot = true
}