output "public_ip" {
  value = aws_instance.fullstack_single.public_ip
}

output "express_url" {
  value = "http://${aws_instance.fullstack_single.public_ip}:3000"
}

output "flask_url" {
  value = "http://${aws_instance.fullstack_single.public_ip}:5000"
}
