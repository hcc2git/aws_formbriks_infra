terraform {
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
  backend "s3" {
    # Update these to match your specific S3 bucket from Layer 01
    bucket         = "hc-terraform-state-809849146057" 
    key            = "layers/05-event-engine/terraform.tfstate"
    region         = "eu-north-1"
    dynamodb_table = "hc-terraform-locks"
  }
}

provider "aws" {
  region  = "eu-north-1"
  profile = "PowerUserAccess-809849146057"
}

locals {
  name_prefix  = "hc-event"
  # The "Hail Mary" hard-coded role for Lambda
  lab_role_arn = "arn:aws:iam::809849146057:role/LabRole"
}

# 1. SQS Queue (The Buffer)
resource "aws_sqs_queue" "webhook_queue" {
  name                      = "${local.name_prefix}-queue"
  message_retention_seconds = 86400 # 1 day
}

# 2. Lambda Function (The Processor)
# Note: You'll need a dummy 'lambda_function.zip' in this folder to plan/apply
resource "aws_lambda_function" "processor" {
  filename      = "lambda_function.zip"
  function_name = "${local.name_prefix}-processor"
  role          = local.lab_role_arn # Hard-coded bypass
  handler       = "index.handler"
  runtime       = "nodejs18.x"

  environment {
    variables = {
      QUEUE_URL = aws_sqs_queue.webhook_queue.id
    }
  }
}

# 3. API Gateway (The Entry Point)
resource "aws_apigatewayv2_api" "webhook_api" {
  name          = "${local.name_prefix}-api"
  protocol_type = "HTTP"
}

resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.webhook_api.id
  name        = "$default"
  auto_deploy = true
}

# 4. API Gateway to Lambda Integration
resource "aws_apigatewayv2_integration" "lambda_inst" {
  api_id           = aws_apigatewayv2_api.webhook_api.id
  integration_type = "AWS_PROXY"
  integration_uri  = aws_lambda_function.processor.invoke_arn
}

resource "aws_apigatewayv2_route" "webhook_route" {
  api_id    = aws_apigatewayv2_api.webhook_api.id
  route_key = "POST /webhook"
  target    = "integrations/${aws_apigatewayv2_integration.lambda_inst.id}"
}

# 5. Permission for API Gateway to call Lambda
resource "aws_lambda_permission" "api_gw" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.processor.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.webhook_api.execution_arn}/*/*"
}
