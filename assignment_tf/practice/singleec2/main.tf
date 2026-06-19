terraform {
  required_providers {
    aws={
        source = "hashicorp/aws"
        version = "~> 6.0"
    }
  }
}

provider "aws" {
    access_key = var.access_key
    secret_key = var.secret_key
    region = var.region
}

resource "aws_vpc" "my_vpc" {
    cidr_block = "10.0.0.0/16"
    enable_dns_support = true
    enable_dns_hostnames = true
    tags = {
      Name = "my_costum_vpc"
    }
}

resource "aws_internet_gateway" "igw" {
    vpc_id = aws_vpc.my_vpc.id
    tags = {
      Name = "igw"
    }
}

resource "aws_subnet" "public_subnet_1" {
    vpc_id = aws_vpc.my_vpc.id
    cidr_block = "10.0.1.0/24"
    map_public_ip_on_launch = true
    availability_zone = "eu-north-1a"
    tags = {
      Name = "subnet_1"
    }  
}

resource "aws_subnet" "public_subnet_2" {
    vpc_id = aws_vpc.my_vpc.id
    cidr_block = "10.0.2.0/24"
    map_public_ip_on_launch = true
    availability_zone = "eu-north-1b"
    tags = {
      Name = "subnet_2"
    }
}

resource "aws_route_table" "rtw" {
    vpc_id = aws_vpc.my_vpc.id
    route{
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.igw.id
    }
    tags = {
      Name = "rtw"
    }
}

resource "aws_route_table_association" "rtw1" {
    subnet_id = aws_subnet.public_subnet_1.id
    route_table_id = aws_route_table.rtw.id
}

resource "aws_route_table_association" "rtw2" {
    subnet_id = aws_subnet.public_subnet_2.id
    route_table_id = aws_route_table.rtw.id
}

resource "aws_security_group" "sg" {
    name = "sg"
    description = "Allow http access from Flask (8000) and express (3000) and SSH"
    vpc_id = aws_vpc.my_vpc.id
    ingress{
        from_port =8000
        to_port =8000
        protocol ="tcp"
        cidr_blocks = [ "0.0.0.0/0" ]
    } 
    ingress{
        from_port = 3000
        to_port = 3000
        protocol = "tcp"
        cidr_blocks = [ "0.0.0.0/0" ]
    }
    ingress{
        from_port = 22
        to_port = 22
        protocol = "tcp"
        cidr_blocks = [ "0.0.0.0/0" ]
    }
    ingress{
        from_port = 80
        to_port = 80
        protocol = "tcp"
        cidr_blocks = [ "0.0.0.0/0" ]
    }
    egress{
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = [ "0.0.0.0/0" ]
    }
}

resource "aws_instance" "my_server" {
    ami = var.ami
    instance_type = "t3.micro"
    key_name = "new-key-pair"
    vpc_security_group_ids = [aws_security_group.sg.id]
    subnet_id = aws_subnet.public_subnet_1.id

    user_data = file("${path.module}/install.sh")

    tags = {
      Name = "Flask-Express-server"
    } 
}


