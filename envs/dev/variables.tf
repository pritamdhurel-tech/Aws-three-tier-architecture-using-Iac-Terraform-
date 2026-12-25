variable "env" {
    description = "This is the environment of the project"
    type = string
  
}

variable "app_domain_name" {
    description = "This is the domain name to resolve the public ip of alb."
    type = string
  
}

variable "app_port" {
    description = "This is the port for the Application load balance to communicate with application tier"
    type = number
}

# Network data
variable "vpc_cidr_block" {
    description = "This is the cidr block for vpc."
    type = string
}

variable "public_subnets_cidrs" {
    description = "This is the cidr block for public subnets."
    type = list(string)
}

variable "private_subnets_cidrs" {
    description = "This is the cidr block for private subnets."
    type = list(string)
}

variable "availability_zones" {
    description = "This is the availability zones to deploy the subnets and resources."
    type = list(string)
  
}

variable "instance_type" {
    description = "This is the type of instance."
    type = string
}

variable "volume_size" {
    description = "This is the volume size of the instances from dev/prd."
    type = number
  
}

variable "volume_type" {
    description = "This is the volume type of the instances from dev/prd."
    type = string
  
}

variable "database_subnets_cidrs" {
    description = "This is the cidr block for database subnets."
    type = list(string)
}

variable "api_origin_domain" {
  description = "This is the domain of cloudfront pointed to the api origin"
  type = string
}

variable "frontend_domains_names" {
  description = "This is the domains for Route 53 to route traffic to the cloudfront to get the page."
  type = list(string)
}

variable "cloudfront_domain" {
  description = "This is the domain name of the hosted zone."
  type = string
}

# variable "cloudfront_certificate_arn" {
#     description = "This is the arn of certificated for cloudfront on us-east-1 by acm"
#     type = string
  
# }

# 
# variable "origin_secret" {
#     description = "This is the origin secret of certificate."
#     type = string
  
# }
