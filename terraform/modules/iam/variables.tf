variable "environment" {
  description = "Environment name (e.g. dev, staging, prod) used for tagging and naming"
  type        = string
}

variable "s3_bucket_arn" {
  description = "ARN of the S3 bucket the EC2 instance should have access to"
  type        = string
}
