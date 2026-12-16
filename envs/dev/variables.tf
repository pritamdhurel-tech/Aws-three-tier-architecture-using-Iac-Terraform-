variable "env" {
    description = "This is the environment of the project"
    type = string
  
}

variable "aws_domain_name" {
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