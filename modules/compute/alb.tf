# data "aws_acm_certificate" "albCertificate" {
#     domain = var.app_domain_name
#     statuses = ["ISSUED"]
#     most_recent = true
  
# }


resource "aws_lb" "myProjectLoadBalancer" {
    name = "${var.env}-My-3-Tier-Load-Balancer"
    internal = false
    load_balancer_type = "application"

    security_groups = [var.alb_sg_id]

    subnets = var.public_subnet_ids

    enable_deletion_protection = false
    tags = {
      Name = "${var.env}-My-Project-Load-Balancer"
    }
  
}

resource "aws_lb_target_group" "albTargetGroup" {
    name = "${var.env}-Backend-Target-Group"
    port = var.app_port
    protocol = "HTTPS"
    vpc_id = var.aws_vpc_id
    target_type = "instance"

    health_check {
      enabled = true
      path = "/health"
      protocol = "HTTP"
      port = "traffic-port"
      matcher = "200"
      interval = 30
      healthy_threshold = 2
      unhealthy_threshold = 3
      timeout = 5

    }

    tags = {
      Name = "${var.env}-Application-Load-Balancer-Target-Groups"
    }
  
}

resource "aws_alb_listener" "myHTTPS" {
    load_balancer_arn = aws_lb.myProjectLoadBalancer.arn

    port = 443
    protocol = "HTTPS"

    # certificate_arn = data.aws_acm_certificate.albCertificate
    # ssl_policy = ""

    default_action {
      type = "forward"
      target_group_arn = aws_lb_target_group.albTargetGroup.arn
    }
}



