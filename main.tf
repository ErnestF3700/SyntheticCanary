resource "aws_s3_bucket" "canaryPNG" {
  bucket = "canarypng-${var.environment}-${random_id.suffix.hex}"

  tags = {
    Name        = "CANARY"
    Environment = var.environment
  }
}

resource "random_id" "suffix" {
  byte_length = 4
}

resource "aws_iam_role" "canary_rol" {
  name = "SyntheticRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "synthetics.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_synthetics_canary" "mycanary" {
  name                 = "mycanary" # nazwa z AWS Console
  artifact_s3_location = "s3://canarypng-env-513bf3e6"
  execution_role_arn   = "arn:aws:iam::123456789012:role/SyntheticRole"
  handler              = "loadBlueprint.handler"
  runtime_version      = "syn-nodejs-puppeteer-10.1"

  schedule {
    expression = "rate(5 minutes)"
  }

  run_config {
    timeout_in_seconds = 60
  }
}
