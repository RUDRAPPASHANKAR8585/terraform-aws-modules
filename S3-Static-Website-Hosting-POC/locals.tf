
# --------------------------------------------------
# Existing Logging Destinations
# --------------------------------------------------

data "aws_s3_bucket" "logging" {
  provider = aws.logging_s3

  count = (
    var.cloudfront_enable_logging &&
    contains(["S3", "LEGACY_S3"], var.cloudfront_logging_destination_type)
  ) ? 1 : 0

  bucket = var.cloudfront_existing_s3_bucket_name
}

data "aws_cloudwatch_log_group" "logging" {
  count = (
    var.cloudfront_enable_logging &&
    var.cloudfront_logging_destination_type == "CLOUDWATCH_LOGS"
  ) ? 1 : 0

  name = var.cloudfront_existing_cloudwatch_log_group_name
}

data "aws_kinesis_firehose_delivery_stream" "logging" {
  count = (
    var.cloudfront_enable_logging &&
    var.cloudfront_logging_destination_type == "KINESIS_FIREHOSE"
  ) ? 1 : 0

  name = var.cloudfront_existing_firehose_stream_name
}


# --------------------------------------------------
# Root Module Locals
# --------------------------------------------------

locals {

  # ------------------------------------------------
  # CloudFront Logging Configuration
  # ------------------------------------------------

  cloudfront_logging = {
    legacy = (
      var.cloudfront_enable_logging &&
      var.cloudfront_logging_destination_type == "LEGACY_S3"
      ) ? {
      bucket_domain_name = data.aws_s3_bucket.logging[0].bucket_domain_name
      prefix             = var.cloudfront_logging_s3_prefix
      include_cookies    = var.cloudfront_logging_include_cookies
    } : null

    v2 = (
      var.cloudfront_enable_logging &&
      var.cloudfront_logging_destination_type != "LEGACY_S3"
      ) ? {
      source_name      = var.cloudfront_logging_source_name
      destination_name = var.cloudfront_logging_destination_name

      destination_resource_arn = (
        var.cloudfront_logging_destination_type == "S3"
        ? data.aws_s3_bucket.logging[0].arn
        : var.cloudfront_logging_destination_type == "CLOUDWATCH_LOGS"
        ? data.aws_cloudwatch_log_group.logging[0].arn
        : data.aws_kinesis_firehose_delivery_stream.logging[0].arn
      )

      output_format = var.cloudfront_logging_output_format

      s3_delivery_configuration = (
        var.cloudfront_logging_destination_type == "S3"
        ) ? {
        suffix_path                 = var.cloudfront_logging_s3_suffix_path
        enable_hive_compatible_path = var.cloudfront_logging_s3_hive_compatible_path
      } : null
    } : null
  }


  # ------------------------------------------------
  # CloudFront Pricing Configuration
  # ------------------------------------------------

  cloudfront_pricing_model = try(
    var.pricing.model,
    "PAY_AS_YOU_GO"
  )

  cloudfront_plan_tier = try(
    var.pricing.flat_rate.plan_tier,
    null
  )

  cloudfront_selected_plan = (
    local.cloudfront_pricing_model == "FLAT_RATE"
    ? local.cloudfront_plan_tier
    : "PAY_AS_YOU_GO"
  )


  # ------------------------------------------------
  # WAF Creation Strategy
  # ------------------------------------------------

  # Create existing custom WAF only when requested
  create_custom_waf = var.waf_enabled

  # Create baseline WAF when flat-rate pricing is
  # selected and custom WAF is disabled
  create_default_waf = (
    local.cloudfront_pricing_model == "FLAT_RATE" &&
    !var.waf_enabled
  )

  # CloudFront must use a Web ACL for every flat-rate plan
  selected_waf_enabled = (
    local.create_custom_waf ||
    local.create_default_waf
  )

  # Select the correct Web ACL ARN
  selected_waf_web_acl_arn = (
    local.create_custom_waf
    ? module.waf[0].web_acl_arn
    : local.create_default_waf
    ? aws_wafv2_web_acl.default[0].arn
    : null
  )

}
