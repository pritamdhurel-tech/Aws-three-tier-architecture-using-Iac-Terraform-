# ALB certificate
data "aws_acm_certificate" "albCertificate" {
    domain = var.app_domain_name
    statuses = ["ISSUED"]
    most_recent = true
  
}


# Load Balancer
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

# Application Load balancer target group
resource "aws_lb_target_group" "albTargetGroup" {
    name = "${var.env}-Backend-Target-Group"
    port = var.app_port
    protocol = "HTTP" # connection is already on private network and my app also communicate using http. 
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

# Application Load Balancer listener
# listen to HTTPS
resource "aws_alb_listener" "myHTTPS" {
    load_balancer_arn = aws_lb.myProjectLoadBalancer.arn

    port = 443
    protocol = "HTTPS"

    certificate_arn = data.aws_acm_certificate.albCertificate.arn
    ssl_policy = "ELBSecurityPolicy-TLS13-1-2-2021-06"

    default_action {
      type = "fixed-response"
      fixed_response {
        content_type = "text/plain"
        message_body = "Forbidden"
        status_code = "403"
      }
    }
}

# ALB  listener rule 
resource "aws_alb_listener_rule" "from_cloudfront" {
  listener_arn = aws_alb_listener.myHTTPS.arn
  priority = 10

  action {
    type = "forward"
    target_group_arn = aws_lb_target_group.albTargetGroup.arn
  }

  condition {
    http_header {
      http_header_name = "X-Origin-Verify"
      values = [ var.origin_secret ]
    }
  }
  
}

# HTTP redirect to HTTPS
resource "aws_lb_listener" "http-to-https" {
  load_balancer_arn = aws_lb.myProjectLoadBalancer.arn

  port = 80
  protocol = "HTTP"


  default_action {
    type = "redirect"
    redirect {
      port = "443"
      protocol = "HTTPS"
      status_code = "HTTP_301"
    }
  }
  
}


