# ============================================
# VPC MODULE
# ============================================
module "vpc" {
  source = "./modules/vpc"

  vpc_cidr            = var.vpc_cidr
  public_subnet_cidr  = var.public_subnet_cidr
  availability_zone   = var.availability_zone
  project_name        = var.project_name
}

# ============================================
# EC2 MODULE
# ============================================
module "ec2" {
  source = "./modules/ec2"

  instance_type     = var.instance_type
  ebs_volume_size   = var.ebs_volume_size
  availability_zone = var.availability_zone
  project_name      = var.project_name

  # Pass VPC module outputs
  vpc_id            = module.vpc.vpc_id
  subnet_id         = module.vpc.public_subnet_id
  security_group_id = module.vpc.security_group_id
}
