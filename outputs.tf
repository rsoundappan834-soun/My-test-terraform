# ============================================
# OUTPUTS
# ============================================
output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

output "public_subnet_id" {
  description = "ID of the public subnet"
  value       = module.vpc.public_subnet_id
}

output "security_group_id" {
  description = "ID of the security group"
  value       = module.vpc.security_group_id
}

output "ec2_instance_id" {
  description = "ID of the EC2 instance"
  value       = module.ec2.ec2_instance_id
}

output "ec2_public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = module.ec2.ec2_public_ip
}

output "ec2_public_dns" {
  description = "Public DNS name of the EC2 instance"
  value       = module.ec2.ec2_public_dns
}

output "ebs_volume_id" {
  description = "ID of the EBS volume"
  value       = module.ec2.ebs_volume_id
}

output "elastic_ip" {
  description = "Elastic IP address (static IP)"
  value       = module.ec2.elastic_ip
}

output "elastic_ip_allocation_id" {
  description = "Allocation ID of the Elastic IP"
  value       = module.ec2.elastic_ip_allocation_id
}

output "web_server_url" {
  description = "URL to access the web server"
  value       = module.ec2.web_server_url
}
