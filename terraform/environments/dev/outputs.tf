output "instance_public_ip" {
  description = "Public IP address of the web server"
  value       = module.ec2.public_ip
}

output "instance_public_dns" {
  description = "Public DNS of the web server"
  value       = module.ec2.public_dns
}

output "s3_bucket_name" {
  description = "Name of the S3 bucket"
  value       = module.s3.bucket_id
}

output "security_group_id" {
  description = "Security group ID"
  value       = module.networking.security_group_id
}

output "worker_public_ips" {
  description = "Public IP addresses of the worker servers"
  value       = module.workers[*].public_ip
}
