
# DNS
provider "aws" {
  region = "ap-south-1"
}

resource "aws_route53_zone" "this" {
  name = "pritam.com.np"
}

output "name_servers" {
  value = aws_route53_zone.this.name_servers
}
