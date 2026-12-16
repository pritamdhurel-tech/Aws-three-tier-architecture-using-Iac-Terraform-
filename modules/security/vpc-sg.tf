# Security Groups for ALB
resource "aws_security_group" "my-Alb-Security-Group" {
    name = "${var.env}-My-Project-Application-load-Balancer-SG"
    description = "Allow HTTPS traffic from Cloudfront to App Tier."
    vpc_id = var.aws_vpc_id

    # allow inbound rules
    ingress {
        from_port = 443
        to_port = 443
        protocol = "tcp"
        description = "HTTPS communication from the Cloudfront"
        # For initial testing only.
        # Restricting this to CloudFront origin-facing IP ranges
        # or use CloudFront VPC origin with private ALB
        cidr_blocks = ["0.0.0.0/0"]

    }

    # egress {
    #     from_port = var.app_port
    #     to_port = var.app_port
    #     protocol = "tcp"
    #     description = "Forward API traffic from cloudfront to backend."
    #     security_groups = [aws_security_group.my-Instance-Security-Group.id]
    # }

    tags = {
      Name = "${var.env}-My-Project-Application-load-balancing-Security-Group"
    }
}



# Security Groups for instance

resource "aws_security_group" "my-Instance-Security-Group" {
    name = "${var.env}-}-My-Project-Application-Tier-Security-Group"
    description = "This will generate a security group for instances."
    vpc_id = var.aws_vpc_id

    # inbound rules
    ingress {
        from_port = var.app_port
        to_port = var.app_port
        protocol = "tcp"
        description = "TO allow inbound communication from ALB security group."
        security_groups = ["0.0.0.0/0"]
        # security_groups = var.cloudfront_ip
    }

    # outbound rules
    egress {
        from_port = 443
        to_port = 443
        protocol = "tcp"
        description = "This helps to allow outbound communication using NAT gateway to Internet."
        cidr_blocks = ["0.0.0.0/0"]

    }

    # egress {
    #     from_port = 5432
    #     to_port = 5432
    #     protocol = "tcp"
    #     description = "This helps to allow outbound communication to database tier"
    #     security_groups = aws_security_group.my-Database-Security-Group.id
    # }

    tags = {
      Name = "${var.env}-My-Project-Application-Tier-Security-Group"
    }
}

# Security Groups for database tier

resource "aws_security_group" "my-Database-Security-Group" {
    name = "${var.env}-My-Project-Database-Tier-Security-Group"
    description = "This will generate database security group"
    vpc_id = var.aws_vpc_id

    # inbound rules
    # ingress {
    #     from_port = 5432
    #     to_port = 5432
    #     protocol = "tcp"
    #     description = "TO allow inbound communication from application security group."
    #     security_groups = aws_security_group.my-Instance-Security-Group.id
    # }

    # outbound/egress rules doesn't need because the database tier will not initiate any outgoing connections. 


    tags = {
      Name = "${var.env}-My-Project-Database-Tier-Security-Group"
    }
}

# *Note 
# The two security groups reference each others, so we will write the rules separately:

# Database ingress rule
resource "aws_vpc_security_group_ingress_rule" "databaseIngressRule" {
    security_group_id = aws_security_group.my-Database-Security-Group.id
    referenced_security_group_id = aws_security_group.my-Instance-Security-Group.id

    ip_protocol = "tcp"
    from_port = 5432
    to_port = 5432
    description = "TO allow inbound communication from application security group."
}

# Application instances rule
resource "aws_vpc_security_group_egress_rule" "applicationTierEgressRule" {
    security_group_id = aws_security_group.my-Instance-Security-Group.id
    referenced_security_group_id = aws_security_group.my-Database-Security-Group.id

    ip_protocol = "tcp"
    from_port = 5432
    to_port = 5432
    description = "This helps to allow outbound communication to database tier"
  
}

# Application load balancer egress rule
resource "aws_vpc_security_group_egress_rule" "albEgressRule" {
    security_group_id = aws_security_group.my-Alb-Security-Group.id
    referenced_security_group_id = aws_security_group.my-Instance-Security-Group.id

    ip_protocol = "tcp"
    from_port = var.app_port
    to_port = var.app_port
    description = "Forward API traffic from cloudfront to backend."
  
}