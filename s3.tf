resource "aws_s3_bucket" "project" {
  bucket = "my-test-project-s3-bucket"

  tags = {
    Name        = "my-test-project-s3-bucket"
    Project     = var.project_name
    Environment = "development"
  }
}

resource "aws_s3_bucket_public_access_block" "project" {
  bucket = aws_s3_bucket.project.id

  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "project" {
  bucket = aws_s3_bucket.project.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_iam_policy" "project_bucket_access" {
  name        = "${var.project_name}-s3-bucket-access"
  description = "Allows the EC2 instance role to list and manage objects in my-test-project-s3-bucket."

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "s3:ListBucket"
        Resource = aws_s3_bucket.project.arn
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject"
        ]
        Resource = "${aws_s3_bucket.project.arn}/*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ec2_project_bucket_access" {
  role       = module.ec2.iam_role_name
  policy_arn = aws_iam_policy.project_bucket_access.arn
}
