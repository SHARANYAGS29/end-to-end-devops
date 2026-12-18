variable "aws_region" {
  default = "ap-south-1"
}

variable "project_name" {
  default = "devops-demo-app"
}

variable "db_username" {
  default = "admin"
}

variable "db_password" {
  description = "Database master password (min 8 chars)"
  type        = string
  sensitive   = true
}