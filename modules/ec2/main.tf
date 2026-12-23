# ============================================
# EC2 MODULE - MAIN RESOURCES
# ============================================

# Using a known Amazon Linux 2 AMI for us-east-1
locals {
  amazon_linux_2_ami = "ami-0453ec754f44f9a4a"
}

# Create EC2 Instance
resource "aws_instance" "web_server" {
  ami                    = local.amazon_linux_2_ami
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [var.security_group_id]

  # Encrypt root EBS volume
  root_block_device {
    encrypted   = true
    volume_type = "gp2"
    volume_size = 8
  }

  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              yum install -y httpd
              systemctl start httpd
              systemctl enable httpd
              echo "<h1>Hello from soundappan to Ec2</h1>" > /var/www/html/index.html
              EOF

  tags = {
    Name = "${var.project_name}-ec2-instance"
  }
}

# Create EBS Volume
resource "aws_ebs_volume" "data_volume" {
  availability_zone = var.availability_zone
  size              = var.ebs_volume_size
  type              = "gp2"
  encrypted         = true

  tags = {
    Name = "${var.project_name}-ebs-volume"
  }
}

# Attach EBS Volume to EC2 Instance
resource "aws_volume_attachment" "ebs_attachment" {
  device_name = "/dev/sdf"
  volume_id   = aws_ebs_volume.data_volume.id
  instance_id = aws_instance.web_server.id
}

# Allocate Elastic IP
resource "aws_eip" "web_server_eip" {
  domain = "vpc"

  tags = {
    Name = "${var.project_name}-eip"
  }
}

# Associate Elastic IP with EC2 Instance
resource "aws_eip_association" "web_server_eip_assoc" {
  instance_id   = aws_instance.web_server.id
  allocation_id = aws_eip.web_server_eip.id
}
