# Terraform AWS Infrastructure

This Terraform configuration creates a complete AWS infrastructure with VPC, EC2 instance, and EBS volume.

## Resources Created

- **VPC**: Virtual Private Cloud with DNS support
- **Internet Gateway**: For internet access
- **Public Subnet**: Subnet with public IP assignment
- **Route Table**: Routes traffic to internet gateway
- **Security Group**: Allows SSH (22), HTTP (80), and HTTPS (443)
- **EC2 Instance**: Amazon Linux 2 instance with Apache web server
- **EBS Volume**: Additional storage volume (20GB gp3)
- **Volume Attachment**: Attaches EBS volume to EC2 instance

## Prerequisites

1. **AWS Account**: Active AWS account
2. **AWS CLI**: Installed and configured with credentials
3. **Terraform**: Version 1.0 or higher

## Step-by-Step Deployment

### Step 1: Configure AWS Credentials

```bash
# Option 1: Configure AWS CLI
aws configure

# Option 2: Set environment variables
export AWS_ACCESS_KEY_ID="your-access-key"
export AWS_SECRET_ACCESS_KEY="your-secret-key"
export AWS_DEFAULT_REGION="us-east-1"
```

### Step 2: Initialize Terraform

```bash
terraform init
```

This downloads the AWS provider plugin.

### Step 3: Review the Configuration (Optional)

Customize variables by creating a `terraform.tfvars` file:

```hcl
aws_region        = "us-east-1"
vpc_cidr          = "10.0.0.0/16"
instance_type     = "t2.micro"
ebs_volume_size   = 20
project_name      = "my-project"
```

### Step 4: Format and Validate

```bash
# Format the code
terraform fmt

# Validate the configuration
terraform validate
```

### Step 5: Plan the Deployment

```bash
terraform plan
```

Review the execution plan to see what will be created.

### Step 6: Apply the Configuration

```bash
terraform apply
```

Type `yes` when prompted to confirm.

### Step 7: Access Your Resources

After successful deployment, Terraform will display outputs including:
- VPC ID
- EC2 Instance ID and Public IP
- EBS Volume ID
- Web Server URL

Access the web server:
```bash
# Open in browser using the output URL
# Or curl
curl http://<ec2-public-ip>
```

### Step 8: SSH into EC2 Instance (Optional)

```bash
# Note: You'll need to add a key pair to the EC2 configuration
ssh -i your-key.pem ec2-user@<ec2-public-ip>
```

### Step 9: Mount the EBS Volume (On EC2 Instance)

```bash
# Check if volume is attached
lsblk

# Create filesystem
sudo mkfs -t ext4 /dev/sdf

# Create mount point
sudo mkdir /data

# Mount the volume
sudo mount /dev/sdf /data

# Make it permanent (add to /etc/fstab)
echo '/dev/sdf /data ext4 defaults,nofail 0 2' | sudo tee -a /etc/fstab
```

## Cleanup

To destroy all created resources:

```bash
terraform destroy
```

Type `yes` when prompted.

## File Structure

```
├── provider.tf      # Provider configuration
├── variables.tf     # Input variables
├── vpc.tf          # VPC, subnet, security group
├── ec2.tf          # EC2 instance and EBS volume
├── outputs.tf      # Output values
└── README.md       # This file
```

## Cost Estimate

Approximate monthly costs (us-east-1):
- t2.micro EC2 instance: ~$8.50/month
- 20GB gp3 EBS volume: ~$1.60/month
- VPC components: Free
- Data transfer: Variable

**Total: ~$10/month** (excluding data transfer)

## Customization

Edit [variables.tf](variables.tf) to change:
- AWS region
- VPC CIDR blocks
- Instance type
- EBS volume size
- Project naming

## Security Notes

⚠️ **Warning**: The security group allows SSH from anywhere (0.0.0.0/0). For production:
1. Restrict SSH to your IP address
2. Use AWS Systems Manager Session Manager instead of SSH
3. Add a key pair to the EC2 instance
4. Enable encryption for EBS volumes
5. Use IAM roles for EC2 instance permissions

## Troubleshooting

**Issue**: "No valid credential sources found"
- **Solution**: Configure AWS credentials using `aws configure`

**Issue**: "Error launching source instance: Unsupported"
- **Solution**: Check if t2.micro is available in your region

**Issue**: Resource quota exceeded
- **Solution**: Check your AWS account limits in the Service Quotas console
# My-test-terraform
