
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
  # db_secret_arn 
  private_subnet_ids = module.network.private_subnet_ids
  instance_type = var.instance_type
  volume_size = var.volume_size
  volume_type = var.volume_type
    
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

