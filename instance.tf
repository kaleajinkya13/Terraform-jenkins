terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "3.74.3"
    }
  }
}

provider "aws" {
	region= "us-east-1"
}

resource "aws_vpc" "main" {
  cidr_block       = "10.0.0.0/16"
  instance_tenancy = "default"

  tags = {
    Name = "my-vpc"
  }
}

resource "aws_subnet" "sub1" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.1.0/24"

  tags = {
    Name = "mysub1"
  }
}

resource "aws_security_group" "ab_sg" {
  name        = "allow_ssh"
  vpc_id      = aws_vpc.main.id

  ingress {
    description      = "SSH from VPC"
    from_port        = 22
    to_port          = 22
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

 egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

  tags = {
    Name = "allow_ssh"
  }
}


resource "aws_instance" "myinstance" {
	 ami = "ami-084568db4383264d4"
	 instance_type = "t2.micro"
	 associate_public_ip_address = true
         vpc_security_group_ids = [aws_security_group.ab_sg.id]
	 subnet_id = aws_subnet.sub1.id
	 key_name = "my-key"
	 count = 1
	  tags = {
    Name = "my-instance"
  }
}
