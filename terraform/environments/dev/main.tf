terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# --- Data source: default VPC (simplest starting point for a learning project) ---
data "aws_vpc" "default" {
  default = true
}

# --- Networking module: security group ---
module "networking" {
  source = "../../modules/networking"

  vpc_id           = data.aws_vpc.default.id
  environment      = var.environment
  ssh_allowed_cidr = var.ssh_allowed_cidr
}

# --- S3 module: application bucket ---
module "s3" {
  source = "../../modules/s3"

  environment = var.environment
  bucket_name = var.bucket_name
}

# --- IAM module: role + instance profile (depends on S3 bucket ARN) ---
module "iam" {
  source = "../../modules/iam"

  environment   = var.environment
  s3_bucket_arn = module.s3.bucket_arn
}

# --- EC2 module: the web server itself ---
module "ec2" {
  source = "../../modules/ec2"

  environment            = var.environment
  instance_type          = var.instance_type
  key_name               = var.key_name
  security_group_id      = module.networking.security_group_id
  instance_profile_name  = module.iam.instance_profile_name
}

# --- Worker instances: additional servers managed remotely via Ansible ---
module "workers" {
  source = "../../modules/ec2"
  count  = var.worker_count

  environment            = var.environment
  instance_type          = var.instance_type
  key_name               = var.key_name
  security_group_id      = module.networking.security_group_id
  instance_profile_name  = module.iam.instance_profile_name
  name_suffix             = "-worker-${count.index + 1}"
}
