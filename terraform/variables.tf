
variable "aws_region" {
  description = "AWS region where infrastructure will be deployed"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Name of our AWS project"
  type        = string
  default     = "aws-two-az-cloudops-lab"
}

variable "vpc_cidr" {
  description = "CIDR block for our custom VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "admin_ip_cidr" {
  description = "Public IP address allowed to access Bastion through SSH"
  type        = string
}