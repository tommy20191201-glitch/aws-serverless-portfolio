variable "aws_region" {
  description = "AWS Region"
  type        = string
  default     = "ap-northeast-1"
}

variable "app_name" {
  description = "Application Name"
  type        = string
  default     = "serverless-todos"
}

variable "environment" {
  description = "Environment"
  type        = string
  default     = "prod"
}
