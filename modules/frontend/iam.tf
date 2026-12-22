# Adding Iam policy to allow cloudfront to read S3 without making its public.
data "aws_iam_policy_document" "frontend_bucket_policy" {
    statement {
      sid = "AllowCloudFrontRead"
      effect = "Allow"

      actions = [
        "s3:GetObject"
      ]


      resources = [
        "${aws_s3_bucket.myModuleBucket.arn}/*"
      ]

      principals {
        type = "Service"

        identifiers = [ 
            "cloudfront.amazonaws.com"
         ]
      }

      condition {
        test = "StringEquals"
        variable = "AWS:SourceArn"

        values = [
            aws_cloudfront_distribution.myCloudfrontDistribution.arn
        ]
      }
    }
  
}