# EC2 instances need an IAM role to:
# - Connect to AWS Systems Manager without SSH.
# - Access your DynamoDB table.
# - Use AWS services without storing AWS access keys inside your application.

#Instance access policy
resource "aws_iam_role" "ec2Instance-role" {
    name = "${var.env}-ec2Instance-role"

    assume_role_policy = jsonencode({

        Version = "2012-10-17"

        Statement = [{
            Effect = "Allow"

            Principal = {
                Service = "ec2.amazonaws.com"
            }

            Action = "sts:AssumeRole"

    }]

    })

    tags = {
      Name = "${var.env}-ec2Instance-role"
    }
  
}


# Attach Systems Manager policy
resource "aws_iam_role_policy_attachment" "ssm-policy" {
    role = aws_iam_role.ec2Instance-role.name

    policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  
}

# DynamoDB read DB secret policy
resource "aws_iam_role_policy" "read_db_secret" {
    name = "${var.env}-read-db-secret"

    role = aws_iam_role.ec2Instance-role.id

    policy = jsonencode({
        Version = "2012-10-17"

        Statement = [
            {
                Effect = "Allow"

                Action = "secretsmanager:GetSecretValue"
                Resource = var.db_secret_arn 
            }
        ]
    })
  
}


# Instance Profile  

# why ? Terraform creates the IAM Policy and IAM Role directly, and the Instance Profile is just an AWS container used to attach that role to an EC2 instance..
resource "aws_iam_instance_profile" "appProfile" {
    name = "${var.env}-app-profile"
    role = aws_iam_role.ec2Instance-role.name
  
}

