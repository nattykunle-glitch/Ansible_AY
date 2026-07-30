variable "environment" {
  description = "Environment name used for tagging and naming"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "key_name" {
  description = "Name of an existing EC2 key pair for SSH access"
  type        = string
}

variable "security_group_id" {
  description = "Security group ID to attach to the instance"
  type        = string
}

variable "instance_profile_name" {
  description = "IAM instance profile name to attach to the instance"
  type        = string
}

variable "name_suffix" {
  description = "Optional suffix appended to the instance Name tag (e.g. '-worker-1')"
  type        = string
  default     = ""
}
