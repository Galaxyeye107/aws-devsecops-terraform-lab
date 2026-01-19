variable "aws_region" {
  default = "ap-southeast-1"
}

variable "project_name" {
  default = "learn-devsecops"
}

variable "vpc_cidr" {
  default = "10.0.0.0/16" # Dải IP cho toàn bộ mạng nội bộ
}