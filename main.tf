terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}
# Automatically find the latest Ubuntu 24.04 AMI instead of hardcoding an ID
# (AMI IDs change over time and differ per region, so hardcoding one is fragile)
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical's official AWS account

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

resource "aws_security_group" "taskapi_sg" {
  name        = "taskapi-terraform-sg"
  description = "Allow SSH and HTTP for taskapi"

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # widened for now since your IP changes; tighten later
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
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

resource "aws_instance" "taskapi_server" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = var.key_name # references your EXISTING key pair, doesn't create a new one
  vpc_security_group_ids = [aws_security_group.taskapi_sg.id]
  user_data              = file("setup.sh")

  tags = {
    Name = "taskapi-server-terraform"
  }
}
# test comment
