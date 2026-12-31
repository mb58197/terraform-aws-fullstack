terraform {
  backend "s3" {
    bucket = "mb58197-terraform-state-bucket"
    key    = "part2-separate-ec2/terraform.tfstate"
    region = "ap-south-1"
  }
}
