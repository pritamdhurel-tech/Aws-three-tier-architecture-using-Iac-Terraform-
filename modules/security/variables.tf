# Environment of the infrastructure
variable "env" {
    description = "This is the environment of the infrastructure"
    type = string

    validation {
    condition     = contains(["dev", "stg", "prd"], var.env)
    error_message = "Environment must be one of: dev, stg, prd."
  }
  
}

variable "app_port" {
    description = "This is the port assigned to the instances which helps with communication between alb and instances."
    type = number
  
}

variable "aws_vpc_id" {
    description = "This is the id from the network modules."
    type = string
}