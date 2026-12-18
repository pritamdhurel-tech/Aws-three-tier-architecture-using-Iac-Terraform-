# custom VPC

resource "aws_vpc" "myProject-vpc" {
    cidr_block = var.vpc_cidr_block

    enable_dns_support = true
    enable_dns_hostnames = true

    tags = {
      Name = "${var.env}-My_3_tier_architecture_project"
    }
  
}


# public subnet for NAT gateways and load balancer.

resource "aws_subnet" "myPublicSubnets" {
    count = length(var.public_subnets_cidrs)

    vpc_id = aws_vpc.myProject-vpc.id
    cidr_block = var.public_subnets_cidrs[count.index]
    availability_zone = var.availability_zones[count.index]

    map_public_ip_on_launch = true

    tags = {
      Name = "${var.env}-Public-subnet-${count.index + 1}"
    }
  
}

# private subnet for Application Tier

resource "aws_subnet" "myPrivateSubnets" {
    count = length(var.private_subnets_cidrs)

    vpc_id = aws_vpc.myProject-vpc.id
    cidr_block = var.private_subnets_cidrs[count.index]
    availability_zone = var.availability_zones[count.index]

    map_public_ip_on_launch = false

    tags = {
      Name = "${var.env}-Private-subnet-${count.index + 1}"
    }
  
}

# private subnet for Application Tier
resource "aws_subnet" "myDatabaseSubnets" {
    count = length(var.database_subnets_cidrs)

    vpc_id = aws_vpc.myProject-vpc.id
    cidr_block = var.database_subnets_cidrs[count.index]
    availability_zone = var.availability_zones[count.index]

    map_public_ip_on_launch = false

    tags = {
      Name = "${var.env}-Database-subnet-${count.index + 1}"
    }
  
}

# Internet gateway (igw)

resource "aws_internet_gateway" "myProjectInternetGateway" {

    vpc_id = aws_vpc.myProject-vpc.id

    tags = {
      Name = "${var.env}-My-3-Tier-Architecture-Internet-Gateway"
    }
  
}

# Route Table for Public subnets

resource "aws_route_table" "myPublicSubnetRouteTable" {
    vpc_id = aws_vpc.myProject-vpc.id

    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.myProjectInternetGateway.id
    }

    tags = {
      Name = "${var.env}-My-Project-Public-Subnet-Route-Table"
    }
  
}

# Associated Route table with the Public subnets

resource "aws_route_table_association" "publicSubnetAssociation" {
    count = length(var.public_subnets_cidrs)

    subnet_id = aws_subnet.myPublicSubnets[count.index].id
    route_table_id = aws_route_table.myPublicSubnetRouteTable.id

}


# Elastic IPs
resource "aws_eip" "myProjectElasticIPs" {
    count = length(var.public_subnets_cidrs)

    domain = "vpc"
    

    tags = {
      Name = "${var.env}-My_Project-NAT-eIPs-${count.index + 1}"
    }
  
}

# create NAT Gateways
resource "aws_nat_gateway" "myProjectNatGateways" {
    count = length(var.public_subnets_cidrs)
    
    allocation_id = aws_eip.myProjectElasticIPs[count.index].id

    subnet_id = aws_subnet.myPublicSubnets[count.index].id

    tags = {
      Name = "${var.env}-My-Project-NAT-Gateways-${count.index + 1}"
    }

    depends_on = [ 
        aws_internet_gateway.myProjectInternetGateway
     ]
}


# Route Table of Private subnets for NAT gateways 

resource "aws_route_table" "myPrivateSubnetRouteTable" {
    count = length(var.private_subnets_cidrs)

    vpc_id = aws_vpc.myProject-vpc.id

    tags = {
      Name = "${var.env}-My-Project-Private-Subnet-Route-Table-${count.index + 1}"
    }
  
}

# we are trying to 
# create default routes
resource "aws_route" "myPrivateSubnetRoute" {
    count = length(var.private_subnets_cidrs)

    route_table_id = aws_route_table.myPrivateSubnetRouteTable[count.index].id
    destination_cidr_block = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.myProjectNatGateways[count.index].id
  
}


# Associated Route table with the Private subnets

resource "aws_route_table_association" "privateSubnetAssociation" {
    count = length(var.private_subnets_cidrs)

    subnet_id = aws_subnet.myPrivateSubnets[count.index].id
    route_table_id = aws_route_table.myPrivateSubnetRouteTable[count.index].id

}

# Route Table of Database subnets
resource "aws_route_table" "myDatabaseSubnetRouteTable" {
    count = length(var.database_subnets_cidrs)

    vpc_id = aws_vpc.myProject-vpc.id

    tags = {
      Name = "${var.env}-My-Project-Database-Subnet-Route-Table-${count.index + 1}"
    }
  
}


# Associated Route table with the Database subnets

resource "aws_route_table_association" "databaseSubnetAssociation" {
    count = length(var.database_subnets_cidrs)

    subnet_id = aws_subnet.myDatabaseSubnets[count.index].id
    route_table_id = aws_route_table.myDatabaseSubnetRouteTable[count.index].id

}