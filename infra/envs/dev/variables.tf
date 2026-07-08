variable "project" {
  type    = string
  default = "devops-assessment"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "aws_region" {
  type    = string
  default = "ap-south-1"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  type    = list(string)
  default = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  type    = list(string)
  default = ["10.0.11.0/24", "10.0.12.0/24"]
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
  type    = string
  default = "256"
}

variable "task_memory" {
  type    = string
  default = "512"
}

variable "desired_count" {
  type    = number
  default = 1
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
  description = "Small instance class for dev"
  type        = string
  default     = "db.t3.micro"
}

variable "db_username" {
  type      = string
  sensitive = true
  default   = "appadmin"
}

variable "db_password" {
  type      = string
  sensitive = true
  # Never commit real passwords - override via dev.tfvars or TF_VAR_db_password env var
  default = "ChangeMeInDevTfvars!"
}

variable "db_multi_az" {
  type    = bool
  default = false
}

variable "db_backup_retention_period" {
  description = "Short retention for dev"
  type        = number
  default     = 1
}

variable "db_deletion_protection" {
  description = "Disabled in dev for easy teardown"
  type        = bool
  default     = false
}
