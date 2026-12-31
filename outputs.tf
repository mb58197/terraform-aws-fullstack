output "frontend_public_url" {
  value = "http://${aws_instance.frontend_ec2.public_ip}:3000"
}

output "backend_public_url" {
  value = "http://${aws_instance.backend_ec2.public_ip}:5000"
}

output "backend_private_ip" {
  value = aws_instance.backend_ec2.private_ip
}
