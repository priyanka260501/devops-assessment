project     = "devops-assessment"
environment = "prod"
aws_region  = "ap-south-1"

vpc_cidr             = "10.1.0.0/16"
public_subnet_cidrs  = ["10.1.1.0/24", "10.1.2.0/24"]
private_subnet_cidrs = ["10.1.11.0/24", "10.1.12.0/24"]

container_image = "nginx:latest"
container_port  = 80
task_cpu        = "1024"
task_memory     = "2048"
desired_count   = 2

db_engine          = "postgres"
db_engine_version  = "16.3"
db_instance_class  = "db.m6g.large"
db_username        = "appadmin"
# db_password should be passed via TF_VAR_db_password or a secrets manager, not committed here
db_multi_az                = true
db_backup_retention_period = 30
db_deletion_protection     = true
