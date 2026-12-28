data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}

data "archive_file" "lambda_auto_start" {
  type        = "zip"
  source_file = "${path.module}/lambda/auto_start.py"
  output_path = "${path.module}/.terraform/lambda_auto_start.zip"
}

data "archive_file" "lambda_auto_stop" {
  type        = "zip"
  source_file = "${path.module}/lambda/auto_stop.py"
  output_path = "${path.module}/.terraform/lambda_auto_stop.zip"
}

resource "aws_iam_role" "lambda_ec2_control" {
  name = "${var.project_name}-lambda-ec2-control-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
  role       = aws_iam_role.lambda_ec2_control.name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy" "lambda_ec2_control" {
  name = "${var.project_name}-lambda-ec2-control-policy"
  role = aws_iam_role.lambda_ec2_control.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["ec2:StartInstances", "ec2:StopInstances"]
      Resource = "arn:${data.aws_partition.current.partition}:ec2:${var.aws_region}:${data.aws_caller_identity.current.account_id}:instance/${module.ec2.ec2_instance_id}"
    }]
  })
}

resource "aws_lambda_function" "auto_start" {
  function_name    = "${var.project_name}-auto-start"
  role             = aws_iam_role.lambda_ec2_control.arn
  runtime          = "python3.12"
  handler          = "auto_start.lambda_handler"
  filename         = data.archive_file.lambda_auto_start.output_path
  source_code_hash = data.archive_file.lambda_auto_start.output_base64sha256
  timeout          = 30

  environment {
    variables = { INSTANCE_ID = module.ec2.ec2_instance_id }
  }

  depends_on = [aws_iam_role_policy_attachment.lambda_basic_execution, aws_iam_role_policy.lambda_ec2_control]
}

resource "aws_lambda_function" "auto_stop" {
  function_name    = "${var.project_name}-auto-stop"
  role             = aws_iam_role.lambda_ec2_control.arn
  runtime          = "python3.12"
  handler          = "auto_stop.lambda_handler"
  filename         = data.archive_file.lambda_auto_stop.output_path
  source_code_hash = data.archive_file.lambda_auto_stop.output_base64sha256
  timeout          = 30

  environment {
    variables = { INSTANCE_ID = module.ec2.ec2_instance_id }
  }

  depends_on = [aws_iam_role_policy_attachment.lambda_basic_execution, aws_iam_role_policy.lambda_ec2_control]
}

resource "aws_iam_role" "scheduler" {
  name = "${var.project_name}-scheduler-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "scheduler.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "scheduler_invoke_lambdas" {
  name = "${var.project_name}-scheduler-invoke-lambdas"
  role = aws_iam_role.scheduler.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "lambda:InvokeFunction"
      Resource = [aws_lambda_function.auto_start.arn, aws_lambda_function.auto_stop.arn]
    }]
  })
}

resource "aws_scheduler_schedule" "ec2_start" {
  name                         = "${var.project_name}-ec2-start"
  schedule_expression          = "cron(0 10 ? * MON-FRI *)"
  schedule_expression_timezone = "Asia/Kolkata"
  flexible_time_window { mode = "OFF" }

  target {
    arn      = aws_lambda_function.auto_start.arn
    role_arn = aws_iam_role.scheduler.arn
    input    = "{}"
  }
}

resource "aws_scheduler_schedule" "ec2_stop" {
  name                         = "${var.project_name}-ec2-stop"
  schedule_expression          = "cron(0 22 ? * MON-FRI *)"
  schedule_expression_timezone = "Asia/Kolkata"
  flexible_time_window { mode = "OFF" }

  target {
    arn      = aws_lambda_function.auto_stop.arn
    role_arn = aws_iam_role.scheduler.arn
    input    = "{}"
  }
}
