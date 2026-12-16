#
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


resource "aws_launch_template" "applicationTemplate" {
    name = "${var.env}-Application-Tier-Template"
    image_id = data.aws_ami.ubuntu.id # (from data source)
    instance_type = var.instance_type

    vpc_security_group_ids = [var.app_tier_sg_id]

    iam_instance_profile {
      name = aws_iam_instance_profile.app.name
    }

    user_data = filebase64(
        "${path.module}/scripts/install_docker.sh"
    )

    monitoring {
      enabled = true
    }

    metadata_options {
      http_endpoint = "enable"
      http_tokens = "required"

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