output "formbricks_url" {
  description = "The public URL to access Formbricks"
  value       = "http://${data.terraform_remote_state.compute.outputs.alb_dns_name}"
}

output "ecs_service_name" {
  description = "The name of the ECS service"
  value       = aws_ecs_service.fb.name
}

output "cloudwatch_log_group" {
  description = "Where to find the application logs in the AWS Console"
  value       = aws_cloudwatch_log_group.fb.name
}
