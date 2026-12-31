terraform {
  backend "s3" {
    bucket = "mb58197-terraform-state-bucket"
    key    = "part3-ecs-ecr-alb/terraform.tfstate"
    region = "ap-south-1"
  }
}
