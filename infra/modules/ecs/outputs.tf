output "alb_dns_name" {
  description = "Public DNS name of the ALB"
  value       = aws_lb.this.dns_name
}

output "ecs_security_group_id" {
  description = "Security group ID used by ECS tasks - needed by RDS module"
  value       = aws_security_group.ecs.id
}

output "ecs_cluster_id" {
  value = aws_ecs_cluster.this.id
}

output "ecs_service_name" {
  value = aws_ecs_service.this.name
}
