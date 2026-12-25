
# Route 53
locals {
  domain = var.cloudfront_domain
}

data "aws_route53_zone" "thisZone" {
  name = local.domain
}

# IPv4: pritam.com.np  ---> Cloudfront
resource "aws_route53_record" "site_a" {
    zone_id = data.aws_route53_zone.thisZone.zone_id
    name = local.domain
    type = "A"

    alias {
      name = module.frontend.cloudfront_domain_name
      zone_id = module.frontend.cloudfront_zone_id
      evaluate_target_health = false
    }
  
}

# IPv6: same as IPv4
resource "aws_route53_record" "site_aaaa" {
    zone_id = data.aws_route53_zone.thisZone.zone_id
    name = local.domain
    type = "AAAA"

    alias {
      name = module.frontend.cloudfront_domain_name
      zone_id = module.frontend.cloudfront_zone_id
      evaluate_target_health = false
    }
  
}