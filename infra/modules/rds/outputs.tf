output "db_endpoint" {
  description = "RDS connection endpoint"
  value       = aws_db_instance.this.endpoint
}

output "db_instance_id" {
  value = aws_db_instance.this.id
}

output "rds_security_group_id" {
  value = aws_security_group.rds.id
}
