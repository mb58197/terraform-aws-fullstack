terraform {
  backend "s3" {
    bucket = "mb58197-terraform-state-bucket"
    key    = "part1-single-ec2/terraform.tfstate"
    region = "ap-south-1"
  }
}
