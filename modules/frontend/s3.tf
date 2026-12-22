# Creating S3 bucket to store pictures and static files.
resource "aws_s3_bucket" "myModuleBucket" {
    bucket = "${var.env}-3-tier-architecture-static-bucket-223"


    tags = {
      Name = "${var.env}-3-tier-architecture-static-bucket-223"
    }

}

# Blocking Public access to the S3 bucket.
resource "aws_s3_bucket_public_access_block" "myBucketAccessBlock" {
  bucket = aws_s3_bucket.myModuleBucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Enabling versioning on S3
resource "aws_s3_bucket_versioning" "myBucketVersioning" {
  bucket = aws_s3_bucket.myModuleBucket.id

  versioning_configuration {
    status = "Disabled"
    # status = "Enabled" --- for now lets not enable versioning.
  }
  
}

# Allowing Server side Encryption.
resource "aws_s3_bucket_server_side_encryption_configuration" "myBucketServerSideEncryption" {
  bucket = aws_s3_bucket.myModuleBucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
  
}

# S3 bucket policy to allow cloudfront access
resource "aws_s3_bucket_policy" "allowFrontendAccess" {
  bucket = aws_s3_bucket.myModuleBucket.id

  policy = data.aws_iam_policy_document.frontend_bucket_policy.json
  
}