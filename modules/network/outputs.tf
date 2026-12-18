# output "ec2_instances_Public_Ips" {
#     value = aws_instance.myInstance[*].public_ip
#     description = "This helps to print instances public ips"
  
# }

# output "ec2_instances_Public_DNS" {
#     value = aws_instance.myInstance[*].public_dns
#     description = "This helps to print instances public dns"
  
# }

# 
output "aws_vpc_id" {
    value = aws_vpc.myProject-vpc.id
    description = "This helps to transfer vpc id from network module to others modules."
  
}

output "public_subnet_ids" {
    value = aws_subnet.myPublicSubnets[*].id
    description = "This helps to transfer public subnet ids from network module to others modules."
  
}

output "private_subnet_ids" {
    value = aws_subnet.myPrivateSubnets[*].id
    description = "This helps to transfer private subnet ids from network module to others modules."
  
}

output "database_subnet_ids" {
    value = aws_subnet.myDatabaseSubnets[*].id
    description = "This helps to transfer private subnet ids from network module to others modules."
  
}

