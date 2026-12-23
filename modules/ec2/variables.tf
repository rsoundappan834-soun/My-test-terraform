# ============================================
# EC2 MODULE - VARIABLES
# ============================================
variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "ebs_volume_size" {
  description = "Size of EBS volume in GB"
  type        = number
}

variable "availability_zone" {
  description = "Availability zone for resources"
  type        = string
}

variable "project_name" {
  description = "Project name for resource tagging"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID from VPC module"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID from VPC module"
  type        = string
}

variable "security_group_id" {
  description = "Security Group ID from VPC module"
  type        = string
}
