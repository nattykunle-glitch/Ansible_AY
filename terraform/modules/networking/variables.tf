variable "vpc_id" {
  description = "The VPC ID where the security group will be created"
  type        = string
}

variable "environment" {
  description = "Environment name (e.g. dev, staging, prod) used for tagging"
  type        = string
}

variable "ssh_allowed_cidr" {
  description = "CIDR block allowed to SSH into the instance. Restrict this to your own IP in production."
  type        = string
  default     = "0.0.0.0/0"
}
