variable "aws_region" {
  default = "ap-south-1"
}

variable "mongo_uri" {
  type      = string
  sensitive = true
}
