variable "project" {
  type    = string
  default = "devops-assessment"
}

variable "environment" {
  type    = string
  default = "prod"
}

variable "aws_region" {
  type    = string
  default = "ap-south-1"
}

variable "vpc_cidr" {
  type    = string
  default = "10.1.0.0/16"
}

variable "public_subnet_cidrs" {
  type    = list(string)
  default = ["10.1.1.0/24", "10.1.2.0/24"]
}

variable "private_subnet_cidrs" {
  type    = list(string)
  default = ["10.1.11.0/24", "10.1.12.0/24"]
}

variable "container_image" {
  type    = string
  default = "nginx:latest"
}

variable "container_port" {
  type    = number
  default = 80
}

variable "task_cpu" {
  description = "Larger CPU allocation for prod"
  type        = string
  default     = "1024"
}

variable "task_memory" {
  description = "Larger memory allocation for prod"
  type        = string
  default     = "2048"
}

variable "desired_count" {
  description = "Run multiple tasks in prod for availability"
  type        = number
  default     = 2
}

variable "db_engine" {
  type    = string
  default = "postgres"
}

variable "db_engine_version" {
  type    = string
  default = "16.3"
}

variable "db_instance_class" {
  description = "Larger instance class for prod"
  type        = string
  default     = "db.m6g.large"
}

variable "db_username" {
  type      = string
  sensitive = true
  default   = "appadmin"
}

variable "db_password" {
  type      = string
  sensitive = true
  # Never commit real passwords - pass via TF_VAR_db_password or a secrets manager
  default = "ChangeMeInProdSecrets!"
}

variable "db_multi_az" {
  description = "Enable multi-AZ for prod high availability"
  type        = bool
  default     = true
}

variable "db_backup_retention_period" {
  description = "Longer retention for prod"
  type        = number
  default     = 30
}

variable "db_deletion_protection" {
  description = "Enabled in prod to prevent accidental deletion"
  type        = bool
  default     = true
}
