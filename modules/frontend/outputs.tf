
output "cloudfront_distribution_id" {
  value = aws_cloudfront_distribution.myCloudfrontDistribution.id
}

output "cloudfront_domain_name" {
  value = aws_cloudfront_distribution.myCloudfrontDistribution.domain_name
}

output "cloudfront_zone_id" {
  value = aws_cloudfront_distribution.myCloudfrontDistribution.hosted_zone_id
}