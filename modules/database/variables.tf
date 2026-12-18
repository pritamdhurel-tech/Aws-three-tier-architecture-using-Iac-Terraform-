# Environment
variable "env" {
    description = "This is the environment of the infrastructure"
    type = string

    validation {
    condition     = contains(["dev", "stg", "prd"], var.env)
    error_message = "Environment must be one of: dev, stg, prd."
  }
  
}

# Database Subnets 
variable "database_subnets_cidrs" {
  description = "This is the collection of cidrs for database subnets by the envs/dev"
  type = list(string)

  validation {
    condition =  length(var.database_subnets_cidrs) == length(var.availability_zones)
    error_message = "Please, give me exactly one database subnet per availability zone !"
  }
  
}

variable "database_tier_sg_id" {
    description = "Ids of database tier security group."
    type = string
  
}

variable "availability_zones" {
  description = "This is the availability zones enter by the envs/dev"
  type = list(string)
  
}

variable "engine_version" {
  type    = string
  default = "16"
  description = "This is the version of the postgress engine used on this project."
}

variable "instance_class" {
  type    = string
  default = "db.t4g.micro"
  description = "This is the postgress class of the instance used on this project."
}

variable "db_name" {
  type    = string
  default = "threeTierArchitecture"
  description = "This is the name of the postgress database used on this project."
}

variable "db_username" {
  type    = string
  default = "dbadmin"   # "admin" is reserved on RDS Postgres
  description = "This is the username of the postgress database used on this project."
}