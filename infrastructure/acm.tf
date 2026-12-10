resource "aws_acm_certificate" "retail" {
  domain_name       = aws_route53_zone.retail.name
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name    = "retail-certificate"
    Project = "retail-store"
  }
}

resource "aws_route53_record" "certificate_validation" {
  for_each = {
    for dvo in aws_acm_certificate.retail.domain_validation_options :
    dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  zone_id = aws_route53_zone.retail.zone_id
  name    = each.value.name
  type    = each.value.type
  records = [each.value.record]
  ttl     = 60
}

output "retail_certificate_arn" {
  value = aws_acm_certificate.retail.arn
}
resource "aws_acm_certificate_validation" "retail" {
  certificate_arn = aws_acm_certificate.retail.arn

  validation_record_fqdns = [
    for record in aws_route53_record.certificate_validation :
    record.fqdn
  ]
}