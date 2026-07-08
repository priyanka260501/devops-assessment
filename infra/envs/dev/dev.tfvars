project     = "devops-assessment"
environment = "dev"
aws_region  = "ap-south-1"

vpc_cidr             = "10.0.0.0/16"
public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs = ["10.0.11.0/24", "10.0.12.0/24"]

container_image = "nginx:latest"
container_port  = 80
task_cpu        = "256"
task_memory     = "512"
desired_count   = 1

db_engine          = "postgres"
db_engine_version  = "16.3"
db_instance_class  = "db.t3.micro"
db_username        = "appadmin"
# db_password should be passed via TF_VAR_db_password or a secrets manager, not committed here
db_multi_az                = false
db_backup_retention_period = 1
db_deletion_protection     = false
