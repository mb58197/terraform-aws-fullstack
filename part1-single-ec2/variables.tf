variable "aws_region" {
  default = "ap-south-1"
}

variable "instance_type" {
  default = "t3.micro"
}

variable "repo_url" {
  description = "GitHub repository URL containing backend/ and frontend/"
  default     = "https://github.com/mb58197/terraform-aws-fullstack"
}

variable "mongo_uri" {
  description = "MongoDB connection string"
  type        = string
  sensitive   = true
}
