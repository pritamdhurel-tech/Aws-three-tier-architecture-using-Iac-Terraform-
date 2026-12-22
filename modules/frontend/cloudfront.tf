# S3 Origin Access Control (OAC)
resource "aws_cloudfront_origin_access_control" "s3OriginAccessControl" {
    name = "${var.env}-3-Tier-Architecture-s3-OAC"
    description = "To allow cloudfront on access the private s3 bucket without making bucket public."
    origin_access_control_origin_type = "s3"
    signing_behavior = "always"
    signing_protocol = "sigv4"
  
}

# API Origin Request Policy
resource "aws_cloudfront_origin_request_policy" "apiOriginRequestPolicy" {
    name = "${var.env}-3-Tier-Architecture-API-ORP"
    comment = "To forward API headers, cookies and query strings from browser to API"

    headers_config {
      header_behavior = "allExcept"

      headers {
        items = ["host"]
      }

    }
    cookies_config {
      cookie_behavior = "all"
    }

    query_strings_config {
      query_string_behavior = "all"
    }
  
}

# Creating Cache Policies 
# why
# 1. we want to cache static files on edge location bec. its helps to serve content fast and also near them.
# 2. its helps to serve repeated files from edge location and also cut request from going to api and services where they may overwhelm the services.

# How ?
# 1. By caching static files from s3.
# 2. and disable caching on API ORP so a stale data will not be served.

# Frontend cache policy
resource "aws_cloudfront_cache_policy" "frontendCachePolicy" {
    name = "${var.env}-3-Tier-Architecture-frontend-cache-policy"
    comment = "To config cache policy to cache s3's static assets."
    min_ttl = 0          #  --- zero seconds
    default_ttl = 86400  # ---- 24 hrs
    max_ttl = 604800     #----- 7 days
  
  parameters_in_cache_key_and_forwarded_to_origin {
    enable_accept_encoding_brotli = true
    enable_accept_encoding_gzip = true

    cookies_config {
      cookie_behavior = "none"
    }

    headers_config {
      header_behavior = "none"
    }

    query_strings_config {
      query_string_behavior = "none"
    }
  }
}

# API ORP Cache Policy
resource "aws_cloudfront_cache_policy" "myAPICachePolicy" {
    name = "${var.env}-3-Tier-Architecture-API-Cache-Policy"
    comment = "To config policy to not cache on API origin request policy"
    min_ttl = 0
    default_ttl = 0
    max_ttl = 0

    parameters_in_cache_key_and_forwarded_to_origin {
      cookies_config {
        cookie_behavior = "none"
      }
      
      headers_config {
        header_behavior = "none"
      }

      query_strings_config {
        query_string_behavior = "none"
      }
    }
  
}

# CloudFront Distribution
resource "aws_cloudfront_distribution" "myCloudfrontDistribution" {
    enabled = true
    is_ipv6_enabled = true
    comment = "${var.env} Three-Tier Architecture Application."
    web_acl_id = aws_wafv2_web_acl.projectWAF.arn
    price_class = "PriceClass_200"

    default_root_object = "index.html"

    aliases = var.frontend_domains_names

    # Configuration of S3 (frontend) origin
    origin {
      domain_name = aws_s3_bucket.myModuleBucket.bucket_regional_domain_name
      origin_id = "s3-frontend-origin"

      origin_access_control_id = aws_cloudfront_origin_access_control.s3OriginAccessControl.id

    }


    # Configuration of ALB (backend) origin
    origin {
      domain_name = var.api_origin_domain

      origin_id = "alb-api-origin"

      custom_origin_config {
        http_port = 80
        https_port = 443
        origin_protocol_policy = "https-only"

        origin_ssl_protocols = ["TLSv1.2"]
      }

      custom_header {
        name = "X-Origin-Verify"
        value = var.origin_secret
      }
    }


    # Cloudfront default behavior 
    default_cache_behavior {
      target_origin_id = "s3-frontend-origin"

      viewer_protocol_policy = "redirect-to-https"

      allowed_methods = [
        "GET",
        "HEAD",
        "OPTIONS"
      ]

      cached_methods = [
        "GET",
        "HEAD"
      ]

      cache_policy_id = aws_cloudfront_cache_policy.frontendCachePolicy.id

      compress = true

      function_association {
        event_type = "viewer-request"
        function_arn = aws_cloudfront_function.spaRewrite.arn
      }

    }


    # API Behavior of ALB
    ordered_cache_behavior {
      path_pattern = "/api/*"

      target_origin_id = "alb-api-origin"
      viewer_protocol_policy = "redirect-to-https"

      allowed_methods = [
        "GET",
        "POST",
        "HEAD",
        "OPTIONS",
        "PUT",
        "PATCH",
        "DELETE"
      ]

      cached_methods = [
        "GET",
        "HEAD"
      ]

      cache_policy_id = aws_cloudfront_cache_policy.myAPICachePolicy.id

      origin_request_policy_id = aws_cloudfront_origin_request_policy.apiOriginRequestPolicy.id

      compress = true

    }

    # Restrictions

    restrictions {
      geo_restriction {
        restriction_type = "none"
      }
    }


    # SSL Certificate
    dynamic "viewer_certificate" {
        for_each = length(var.frontend_domains_names) == 0 ? [1] : []

        content {
          cloudfront_default_certificate = true
        }
      
    }

    dynamic "viewer_certificate" {
        for_each = length(var.frontend_domains_names) > 0 ? [1] : []

        content {
          acm_certificate_arn = var.cloudfront_certificate_arn
          ssl_support_method = "sni-only"
          minimum_protocol_version = "TLSv1.2_2021"
        }
      
    }

    tags = {
      Name = "${var.env}-My-Project-Cloudfront"
      Environment = var.env
    }

  
}


resource "aws_cloudfront_function" "spaRewrite" {
  name = "${var.env}-3-tier-application-spa-rewrite"
  runtime = "cloudfront-js-2.0"
  publish = true
  code = <<-EOT
  function handler(event) {
  var r = event.request;
  if (!r.uri.includes('.')) { r.uri = '/index.html'; }
  return r;
  }
  EOT
}