# ============================================
# EC2 MODULE - OUTPUTS
# ============================================
output "ec2_instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.web_server.id
}

output "ec2_public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = aws_instance.web_server.public_ip
}

output "ec2_public_dns" {
  description = "Public DNS name of the EC2 instance"
  value       = aws_instance.web_server.public_dns
}

output "ebs_volume_id" {
  description = "ID of the EBS volume"
  value       = aws_ebs_volume.data_volume.id
}

output "elastic_ip" {
  description = "Elastic IP address associated with the EC2 instance"
  value       = aws_eip.web_server_eip.public_ip
}

output "elastic_ip_allocation_id" {
  description = "Allocation ID of the Elastic IP"
  value       = aws_eip.web_server_eip.id
}

output "web_server_url" {
  description = "URL to access the web server"
  value       = "http://${aws_eip.web_server_eip.public_ip}"
}

output "iam_role_name" {
  description = "Name of the EC2 instance IAM role"
  value       = aws_iam_role.web_server.name
}
