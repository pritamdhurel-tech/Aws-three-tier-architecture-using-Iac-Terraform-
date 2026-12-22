# Use a data source instead of hardcoding AMI IDs.
# AMI IDs differ by region and change over time — a data source
# always fetches the latest available image automatically.
data "aws_ami" "ubuntu" {
    most_recent = true
    owners      = ["099720109477"] # Canonical

    filter {
      name = "name"

      values = [
        "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
      ]
    }

    filter {
      name = "virtualization-type"

      values = ["hvm"]
    }

    filter {
      name = "root-device-type"
      values = ["ebs"]
    }

    filter {
      name = "architecture"
      values = ["x86_64"]
    }
  
}

# Launch Templates for Instances.
resource "aws_launch_template" "applicationTemplate" {
    name = "${var.env}-Application-Tier-Template"
    image_id = data.aws_ami.ubuntu.id # (from data source)
    instance_type = var.instance_type

    vpc_security_group_ids = [var.app_tier_sg_id]
    update_default_version = true

    iam_instance_profile {
      name = aws_iam_instance_profile.appProfile.name
    }

    user_data = base64encode(join("\n", [
      file("${path.module}/scripts/install_nginx.sh"),
      file("${path.module}/scripts/install_docker.sh")
    ]))

    # monitoring {
    #   enabled = true
    # } ------------ # expensive because it sends metrics every 1 minute instead of every 5.

    metadata_options {
      http_endpoint = "enabled"
      http_tokens = "required"
      http_put_response_hop_limit = 2

    } # Controls the instance metadata service, where an instance fetches its IAM credentials.

    block_device_mappings {
      device_name = "/dev/sda1"
      ebs {
        volume_size = var.volume_size
        volume_type = var.volume_type
        encrypted = true
      }

    }

    tag_specifications {
      resource_type = "instance"

      tags = {
        Name = "${var.env}-backend-application-instance"
        Environment = var.env
      }
    }

    lifecycle {
      create_before_destroy = true
    }
  
}

# Auto scaling group
resource "aws_autoscaling_group" "myProjectAutoScalingGroup" {
  name = "${var.env}-My-Project-Auto-Scaling-Group"

  min_size = 2
  max_size = 4
  desired_capacity = 2

  vpc_zone_identifier = var.private_subnet_ids
  target_group_arns = [aws_lb_target_group.albTargetGroup.arn]

  health_check_type = "ELB"
  health_check_grace_period = 300

  launch_template {
    id = aws_launch_template.applicationTemplate.id
    version = aws_launch_template.applicationTemplate.latest_version
  }

  instance_refresh {
    strategy = "Rolling"
    preferences {
      min_healthy_percentage = 50
    }
  }

  tag {
    key = "Name"
    value = "${var.env}-backend-autoscaling-instance"
    propagate_at_launch = true
  }

  tag {
    key = "Environment"
    value = var.env
    propagate_at_launch = true
  }

  lifecycle {
    ignore_changes = [ desired_capacity ]
  }

  depends_on = [ aws_alb_listener.myHTTPS ]
}


# Custom CPU configurations
resource "aws_autoscaling_policy" "desiredCPUCapacity" {
  name = "${var.env}-My-desired-CPU-Capacity"
  autoscaling_group_name = aws_autoscaling_group.myProjectAutoScalingGroup.name
  policy_type = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 50  # Keep average CPU near 50%. Above it the ASG adds instances, below it removes them, between min_size 2 and max_size 4.
    }
  
}