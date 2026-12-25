
# # DNS
# provider "aws" {
#   region = "ap-south-1"
# }

# resource "aws_route53_zone" "thisZone" {
#   name = "domain_name.com.np"
# }

# output "name_servers" {
#   value = aws_route53_zone.thisZone.name_servers                      ------- these are for new creation of hosted zone
# }
