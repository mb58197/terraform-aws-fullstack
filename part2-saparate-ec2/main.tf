provider "aws" {
  region = var.aws_region
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

# Custom VPC & Networking
resource "aws_vpc" "part2_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  tags                 = { Name = "Part2-VPC" }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.part2_vpc.id
}

resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.part2_vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "${var.aws_region}a"
  tags                    = { Name = "Part2-Public-Subnet" }
}

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.part2_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
}

resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}

# Security Groups
resource "aws_security_group" "frontend_sg" {
  name   = "part2-frontend-sg"
  vpc_id = aws_vpc.part2_vpc.id

  ingress {
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "backend_sg" {
  name   = "part2-backend-sg"
  vpc_id = aws_vpc.part2_vpc.id

  # Allow public access on port 5000 + direct SG communication from Frontend
  ingress {
    from_port       = 5000
    to_port         = 5000
    protocol        = "tcp"
    cidr_blocks     = ["0.0.0.0/0"]
    security_groups = [aws_security_group.frontend_sg.id]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Backend EC2 (Flask)
resource "aws_instance" "backend_ec2" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public_subnet.id
  vpc_security_group_ids = [aws_security_group.backend_sg.id]

  user_data = <<-EOF
              #!/bin/bash
              apt-get update -y
              apt-get install -y python3 python3-pip python3-venv git
              git clone ${var.repo_url} /opt/app
              cd /opt/app/backend
              python3 -m venv venv
              source venv/bin/activate
              pip install -r requirements.txt
              export MONGO_URI="${var.mongo_uri}"
              nohup python3 app.py > /var/log/flask.log 2>&1 &
              EOF

  tags = { Name = "Part2-Flask-Backend" }
}

# Frontend EC2 (Express)
resource "aws_instance" "frontend_ec2" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public_subnet.id
  vpc_security_group_ids = [aws_security_group.frontend_sg.id]
  depends_on             = [aws_instance.backend_ec2]

  user_data = <<-EOF
              #!/bin/bash
              apt-get update -y
              apt-get install -y git curl
              curl -fsSL https://nodesource.com | bash -
              apt-get install -y nodejs
              git clone ${var.repo_url} /opt/app
              cd /opt/app/frontend
              npm install
              export BACKEND_URL="http://${aws_instance.backend_ec2.private_ip}:5000"
              nohup npm start > /var/log/express.log 2>&1 &
              EOF

  tags = { Name = "Part2-Express-Frontend" }
}
