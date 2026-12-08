data "aws_caller_identity" "current" {}

locals {
  alb_dns   = aws_ssm_parameter.alb_dns.value
  alb_ready = local.alb_dns != "" && local.alb_dns != "pending"
}

resource "aws_ssm_parameter" "alb_dns" {
  name  = "/constrsw/dev/edge/alb-dns-name"
  type  = "String"
  value = "pending"

  lifecycle {
    ignore_changes = [value]
  }

  tags = var.tags
}

resource "aws_s3_bucket" "spa" {
  bucket = "${var.name}-spa-${data.aws_caller_identity.current.account_id}"
  tags   = var.tags
}

resource "aws_s3_bucket_public_access_block" "spa" {
  bucket                  = aws_s3_bucket.spa.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "spa" {
  bucket = aws_s3_bucket.spa.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "spa" {
  bucket = aws_s3_bucket.spa.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = var.kms_key_arn
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_object" "index" {
  bucket       = aws_s3_bucket.spa.id
  key          = "index.html"
  content_type = "text/html"
  content      = "<!doctype html><title>ConstrSW</title><p>O SPA deste ambiente ainda não foi publicado.</p>"

  lifecycle {
    ignore_changes = [content, etag, metadata]
  }
}

resource "aws_cloudfront_origin_access_control" "spa" {
  name                              = "${var.name}-spa"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_acm_certificate" "cloudfront" {
  count    = var.cloudfront_domain == "" ? 0 : 1
  provider = aws.us_east_1

  domain_name       = var.cloudfront_domain
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }

  tags = var.tags
}

resource "aws_cloudfront_function" "route" {
  name    = "${var.name}-route"
  runtime = "cloudfront-js-2.0"
  publish = true
  code    = <<-EOF
    function handler(event) {
      var request = event.request;
      var uri = request.uri;
      if (uri === "/oauth" || uri.indexOf("/oauth/") === 0) {
        request.headers["x-constrsw-route"] = { value: "oauth" };
        request.uri = uri.replace(/^\/oauth/, "") || "/";
      } else if (uri === "/bff" || uri.indexOf("/bff/") === 0) {
        request.headers["x-constrsw-route"] = { value: "bff" };
        request.uri = uri.replace(/^\/bff/, "") || "/";
      } else if (uri === "/api" || uri.indexOf("/api/") === 0) {
        request.headers["x-constrsw-route"] = { value: "bff" };
      }
      return request;
    }
  EOF
}

data "aws_cloudfront_cache_policy" "caching_optimized" {
  name = "Managed-CachingOptimized"
}

data "aws_cloudfront_cache_policy" "caching_disabled" {
  name = "Managed-CachingDisabled"
}

data "aws_cloudfront_origin_request_policy" "all_viewer" {
  name = "Managed-AllViewerExceptHostHeader"
}

resource "aws_cloudfront_function" "spa" {
  name    = "${var.name}-spa-routes"
  runtime = "cloudfront-js-2.0"
  publish = true
  code    = <<-EOF
    function handler(event) {
      var uri = event.request.uri;
      if (uri.endsWith("/")) {
        event.request.uri += "index.html";
      } else if (uri.indexOf(".") === -1) {
        event.request.uri = "/index.html";
      }
      return event.request;
    }
  EOF
}

resource "aws_cloudfront_distribution" "this" {
  enabled             = true
  comment             = "constrsw dev.cloud"
  price_class         = "PriceClass_100"
  default_root_object = "index.html"
  aliases             = var.cloudfront_domain == "" ? [] : [var.cloudfront_domain]

  origin {
    origin_id                = "spa"
    domain_name              = aws_s3_bucket.spa.bucket_regional_domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.spa.id
  }

  dynamic "origin" {
    for_each = local.alb_ready ? [local.alb_dns] : []
    content {
      origin_id   = "alb"
      domain_name = origin.value

      custom_origin_config {
        http_port              = 80
        https_port             = 443
        origin_protocol_policy = "http-only"
        origin_ssl_protocols   = ["TLSv1.2"]
      }
    }
  }

  default_cache_behavior {
    target_origin_id       = "spa"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD", "OPTIONS"]
    cached_methods         = ["GET", "HEAD"]
    compress               = true
    cache_policy_id        = data.aws_cloudfront_cache_policy.caching_optimized.id

    function_association {
      event_type   = "viewer-request"
      function_arn = aws_cloudfront_function.spa.arn
    }
  }

  dynamic "ordered_cache_behavior" {
    for_each = local.alb_ready ? toset(["/oauth", "/oauth/*", "/bff", "/bff/*", "/api", "/api/*"]) : toset([])
    content {
      path_pattern             = ordered_cache_behavior.value
      target_origin_id         = "alb"
      viewer_protocol_policy   = "redirect-to-https"
      allowed_methods          = ["GET", "HEAD", "OPTIONS", "PUT", "PATCH", "POST", "DELETE"]
      cached_methods           = ["GET", "HEAD"]
      compress                 = true
      cache_policy_id          = data.aws_cloudfront_cache_policy.caching_disabled.id
      origin_request_policy_id = data.aws_cloudfront_origin_request_policy.all_viewer.id

      function_association {
        event_type   = "viewer-request"
        function_arn = aws_cloudfront_function.route.arn
      }
    }
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  dynamic "viewer_certificate" {
    for_each = var.cloudfront_domain == "" ? [1] : []
    content {
      cloudfront_default_certificate = true
    }
  }

  dynamic "viewer_certificate" {
    for_each = var.cloudfront_domain == "" ? [] : [1]
    content {
      acm_certificate_arn      = aws_acm_certificate.cloudfront[0].arn
      ssl_support_method       = "sni-only"
      minimum_protocol_version = "TLSv1.2_2021"
    }
  }

  tags = var.tags
}

resource "aws_s3_bucket_policy" "spa" {
  bucket = aws_s3_bucket.spa.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AllowCloudFront"
        Effect    = "Allow"
        Principal = { Service = "cloudfront.amazonaws.com" }
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.spa.arn}/*"
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = aws_cloudfront_distribution.this.arn
          }
        }
      },
      {
        Sid       = "DenyInsecureTransport"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"
        Resource = [
          aws_s3_bucket.spa.arn,
          "${aws_s3_bucket.spa.arn}/*",
        ]
        Condition = {
          Bool = { "aws:SecureTransport" = "false" }
        }
      }
    ]
  })

  depends_on = [aws_s3_bucket_public_access_block.spa]
}
