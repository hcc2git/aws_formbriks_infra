output "ecs_cluster_id" {
  description = "The ID of the ECS Cluster"
  value       = aws_ecs_cluster.this.id
}

output "ecs_cluster_name" {
  description = "The Name of the ECS Cluster"
  value       = aws_ecs_cluster.this.name
}

output "alb_dns_name" {
  description = "The public URL of the Formbricks Load Balancer"
  value       = aws_lb.this.dns_name
}

output "alb_target_group_arn" {
  description = "The ARN of the Target Group for the ECS Service"
  value       = aws_lb_target_group.fb.arn
}

output "alb_security_group_id" {
  description = "The ID of the ALB security group"
  value       = aws_security_group.alb_sg.id
}
