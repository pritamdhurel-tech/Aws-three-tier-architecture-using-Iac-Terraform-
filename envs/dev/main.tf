# Use a data source instead of hardcoding AMI IDs.
# AMI IDs differ by region and change over time — a data source
# always fetches the latest available image automatically.
# data "aws_ami" "ubuntu" {
#   owners      = ["099720109477"]
#   most_recent = true

#   filter {
#     name   = "name"
#     values = ["ubuntu/images/hvm-ssd/*amd64*"]
#   }

#   filter {
#     name   = "state"
#     values = ["available"]
#   }
# }

# compute
module "compute" {
  source = "../../modules/compute"

  env = var.env
  aws_vpc_id = module.network.aws_vpc_id
  alb_sg_id = module.security.alb_sg_id
  public_subnet_ids = module.network.public_subnet_ids
  app_port = module.security.app_port
  app_domain_name = var.aws_domain_name
  app_tier_sg_id = module.security.app_tier_sg_id
  db_secret_arn = module.database.db_secret_arn
    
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

}


module "frontend" {
  source = "../../modules/frontend"

}

module "network" {
  source = "../../modules/network"

  env = var.env
  vpc_cidr_block = var.vpc_cidr_block
  public_subnets_cidrs = var.public_subnets_cidrs
  private_subnets_cidrs = var.private_subnets_cidrs
  availability_zones = var.availability_zones


}

