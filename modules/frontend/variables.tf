variable "env" {
    description = "This is the environment of the project"
    type = string
  
}

variable "acm_certificate_arn" {
    description = "This is the arm of certification issued by acm."
    type = string
  
}

variable "frontend_domains_names" {
    description = "These are domains names used to route users request to my frontend."
    type = list(string)
  
}

variable "cloudfront_certificate_arn" {
    description = "This is an arn a certificate which is used by cloudfront"
    type = string
  
}

variable "api_origin_domain" {
    description = "This is the origin domain of api which why accepts communication."
    type = string
  
}