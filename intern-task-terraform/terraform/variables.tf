variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "Ubuntu 22.04 AMI in us-east-1. This task never launches it."
  type        = string
  default     = "ami-0fd2c44049dd805b8"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "app_port" {
  description = "Port the app listens on. Same as the Dockerfile."
  type        = number
  default     = 5000
}

variable "ssh_cidr" {
  description = "CIDR allowed to SSH. No default, there is no sensible one."
  type        = string
}
