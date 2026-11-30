
output "cloudfront_distribution_id" {
  description = "CloudFront distribution ID."
  value       = module.cloudfront.cloudfront_distribution_id
}

output "cloudfront_distribution_arn" {
  description = "CloudFront distribution ARN."
  value       = module.cloudfront.cloudfront_distribution_arn
}

output "cloudfront_distribution_domain_name" {
  description = "CloudFront distribution domain name."
  value       = module.cloudfront.cloudfront_distribution_domain_name
}

output "cloudfront_distribution_hosted_zone_id" {
  description = "CloudFront distribution hosted zone ID."
  value       = module.cloudfront.cloudfront_distribution_hosted_zone_id
}

output "cloudfront_distribution_status" {
  description = "Current deployment status of the CloudFront distribution."
  value       = module.cloudfront.cloudfront_distribution_status
}

output "cloudfront_waf_web_acl_arn" {
  value = module.cloudfront.cloudfront_waf_web_acl_arn
}

output "cloudfront_pricing_model" {
  value = module.cloudfront.cloudfront_pricing_model
}




output "bucket_name" {
  description = "The name of the S3 bucket."
  value       = module.s3.bucket_name
}

output "bucket_id" {
  description = "The ID of the S3 bucket."
  value       = module.s3.bucket_id
}

output "bucket_arn" {
  description = "The Amazon Resource Name (ARN) of the S3 bucket."
  value       = module.s3.bucket_arn
}

output "bucket_region" {
  description = "The AWS region where the S3 bucket is created."
  value       = module.s3.bucket_region
}

output "bucket_domain_name" {
  description = "The bucket's global domain name."
  value       = module.s3.bucket_domain_name
}

output "bucket_regional_domain_name" {
  description = "The bucket's regional domain name."
  value       = module.s3.bucket_regional_domain_name
}

output "hosted_zone_id" {
  description = "The Route 53 hosted zone ID associated with the S3 bucket's regional endpoint."
  value       = module.s3.hosted_zone_id
}

output "bucket_tags" {
  description = "A map of tags associated with the S3 bucket."
  value       = module.s3.bucket_tags
}




# --------------------------------------------------
# WAF Outputs
# --------------------------------------------------

output "web_acl_id" {
  description = "ID of the custom or default WAF Web ACL."

  value = (
    local.create_custom_waf
    ? module.waf[0].web_acl_id
    : local.create_default_waf
    ? aws_wafv2_web_acl.default[0].id
    : null
  )
}

output "web_acl_arn" {
  description = "ARN of the selected WAF Web ACL."

  value = local.selected_waf_web_acl_arn
}

output "web_acl_name" {
  description = "Name of the selected WAF Web ACL."

  value = (
    local.create_custom_waf
    ? module.waf[0].web_acl_name
    : local.create_default_waf
    ? aws_wafv2_web_acl.default[0].name
    : null
  )
}

output "web_acl_capacity" {
  description = "WCU capacity of the custom WAF Web ACL."

  value = (
    local.create_custom_waf
    ? module.waf[0].web_acl_capacity
    : null
  )
}


# Application configuration
output "application_configuration" {
  description = "Custom WAF application configuration."

  value = (
    local.create_custom_waf
    ? module.waf[0].application_configuration
    : null
  )
}

# IP set details
output "ip_set_arns" {
  description = "Custom WAF IP set ARNs."

  value = (
    local.create_custom_waf
    ? module.waf[0].ip_set_arns
    : null
  )
}