resource "aws_route53_zone" "retail" {
  name = "retail.jiro.c-loud.am"

  tags = {
    Name    = "retail-hosted-zone"
    Project = "retail-store"
  }
}

output "retail_name_servers" {
  description = "Name servers for DNS delegation"
  value       = aws_route53_zone.retail.name_servers
}
resource "aws_route53_zone" "main" {
  name = "jiro.c-loud.am"

  tags = {
    Name    = "jiro-hosted-zone"
    Project = "retail-store"
  }
}

output "main_name_servers" {
  description = "Name servers for parent DNS delegation"
  value       = aws_route53_zone.main.name_servers
}
resource "aws_route53_record" "retail_alias" {
  zone_id = aws_route53_zone.retail.zone_id
  name    = aws_route53_zone.retail.name
  type    = "A"

  alias {
    name                   = aws_lb.main.dns_name
    zone_id                = aws_lb.main.zone_id
    evaluate_target_health = true
  }
}