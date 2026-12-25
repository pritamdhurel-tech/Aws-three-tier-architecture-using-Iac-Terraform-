
# Cloudfront certification
resource "aws_acm_certificate" "cloudfront" {
  provider = aws.cloudfrontRegion
  domain_name = local.domain
  validation_method = "DNS"
  lifecycle {
    create_before_destroy = true
  }
  
}

resource "aws_route53_record" "cloudfrontValidation" {
  for_each = {
    for o in aws_acm_certificate.cloudfront.domain_validation_options : o.domain_name => o
  }

  zone_id = data.aws_route53_zone.thisZone.zone_id
  name = each.value.resource_record_name
  type = each.value.resource_record_type
  records = [each.value.resource_record_value]
  ttl = 60
  allow_overwrite = true
  
}

resource "aws_acm_certificate_validation" "cloudfrontACMValidation" {
  provider = aws.cloudfrontRegion
  certificate_arn = aws_acm_certificate.cloudfront.arn
  validation_record_fqdns = [for r in aws_route53_record.cloudfrontValidation : r.fqdn]
  
}


# Origin secret password generation
resource "random_password" "origin_secret" {
  length = 32
  special = false
  
}


# Modules
# compute
module "compute" {
  source = "../../modules/compute"

  env = var.env
  aws_vpc_id = module.network.aws_vpc_id
  alb_sg_id = module.security.alb_sg_id
  public_subnet_ids = module.network.public_subnet_ids
  app_port = module.security.app_port
  app_domain_name = var.app_domain_name
  app_tier_sg_id = module.security.app_tier_sg_id
  # db_secret_arn 
  private_subnet_ids = module.network.private_subnet_ids
  instance_type = var.instance_type
  volume_size = var.volume_size
  volume_type = var.volume_type
  db_secret_arn = module.database.db_secret_arn
  origin_secret = random_password.origin_secret.result
    
}


#
module "security" {
  source = "../../modules/security"

  env = var.env
  aws_vpc_id = module.network.aws_vpc_id
  app_port = var.app_port
}

module "database" {
  source = "../../modules/database"

  env = var.env
  availability_zones = var.availability_zones
  # db_secret_arn = 
  database_subnets_ids = module.network.database_subnet_ids
  database_tier_sg_id = module.security.database_tier_sg_id

}


module "frontend" {
  source = "../../modules/frontend"

  providers = {
    aws = aws              # default region - (ap-south-1)
    aws.cloudfrontRegion = aws.cloudfrontRegion   # waf region - (us-east-1)

  }

  env = var.env
  api_origin_domain = var.api_origin_domain
  frontend_domains_names = var.frontend_domains_names
  cloudfront_certificate_arn = aws_acm_certificate.cloudfront.arn
  origin_secret = random_password.origin_secret.result



}

module "network" {
  source = "../../modules/network"

  env = var.env
  vpc_cidr_block = var.vpc_cidr_block
  public_subnets_cidrs = var.public_subnets_cidrs
  private_subnets_cidrs = var.private_subnets_cidrs
  availability_zones = var.availability_zones
  database_subnets_cidrs = var.database_subnets_cidrs


}

