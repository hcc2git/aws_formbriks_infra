output "webhook_url" {
  description = "The URL to plug into Formbricks Webhook settings"
  value       = "${aws_apigatewayv2_api.webhook_api.api_endpoint}/webhook"
}

output "sqs_queue_url" {
  value = aws_sqs_queue.webhook_queue.id
}

output "lambda_function_name" {
  value = aws_lambda_function.processor.function_name
}
