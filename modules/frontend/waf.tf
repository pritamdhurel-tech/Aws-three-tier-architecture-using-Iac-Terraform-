resource "aws_wafv2_web_acl" "projectWAF" {
    provider = aws.cloudfrontRegion
    name = "${var.env}-3-tier-architecture-application-cloudfront-waf"
    scope = "CLOUDFRONT"

    default_action {
        allow{}
    }

    rule {
        name = "aws-common"
        priority = 1
        override_action {
            none{}
        }

        statement{
            managed_rule_group_statement {
                name = "AWSManagedRulesCommonRuleSet"
                vendor_name = "AWS"
            }
        }

        visibility_config {
            cloudwatch_metrics_enabled = true
            metric_name = "common"
            sampled_requests_enabled = true

        }

    }
    visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name = "cloudfront-waf"
        sampled_requests_enabled = true
    }

  
}