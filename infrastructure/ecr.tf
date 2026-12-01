resource "aws_ecr_repository" "services" {
  for_each = toset([
    "ui",
    "cart",
    "catalog",
    "checkout",
    "orders"
  ])

  name                 = "retail-${each.key}"
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }
}