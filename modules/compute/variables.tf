# Environment of the infrastructure
variable "env" {
    description = "This is the environment of the infrastructure"
    type = string

    validation {
    condition     = contains(["dev", "stg", "prd"], var.env)
    error_message = "Environment must be one of: dev, stg, prd."
  }
  
}

variable "alb_sg_id" {
    description = "This helps to pass sg-id from security module."
    type = string
  
}

variable "aws_vpc_id" {
    description = "This helps to pass VPC id from network module."
    type = string
  
}

variable "public_subnet_ids" {
    description = "This helps to pass VPC id from network module."
    type = list(string)
}

variable "private_subnet_ids" {
    description = "This helps to pass VPC id from network module."
    type = list(string)
}

variable "app_port" {
    description = "This helps to configure a variable port for the target groups."
    type = number  
}

variable "app_domain_name" {
    description = "This helps to find ip of loadbalance using standard name."
    type = string
  
}

variable "app_tier_sg_id" {
    description = "Ids of app tier security group."
    type = string
  
}

variable "instance_type" {
    description = "This is the instance type used for creating instance."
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

# Database
variable "db_secret_arn" {
    description = "This is the arn of database"
    type = string
  
}

variable "origin_secret" {
    description = "This is the secret between alb and cloudfront. "
    type = string
  
}