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
#---------------------------------------------VPC
resource "aws_vpc" "my_vpc" {
    cidr_block = "10.0.0.0/16"
    enable_dns_hostnames = true
    enable_dns_support = true

    tags = {
      Name = "my_vpc"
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
    availability_zone = var.az1
    tags = {
      Name = "subnet_1"
    }
}

resource "aws_subnet" "public_subnet_2" {
    vpc_id = aws_vpc.my_vpc.id
    cidr_block = "10.0.2.0/24"
    map_public_ip_on_launch = true
    availability_zone = var.az2
    tags = {
      Name = "subnet_2"
    }
}

resource "aws_route_table" "rtw" {
    vpc_id = aws_vpc.my_vpc.id
    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.igw.id
    }
    tags = {
      Name = "rtable"
    }
}

resource "aws_route_table_association" "rtassoc-1" {
    subnet_id = aws_subnet.public_subnet_1.id
    route_table_id = aws_route_table.rtw.id
}

resource "aws_route_table_association" "rtassoc-2" {
    subnet_id = aws_subnet.public_subnet_2.id
    route_table_id = aws_route_table.rtw.id 
}
#-----------------------------------------------------------------Security Groups

resource "aws_security_group" "default-sg" {
    description = "Allow all ssh and http traffic "
    name = "default-sg"
    vpc_id = aws_vpc.my_vpc.id
    ingress {
        description = "SSH"
        from_port = 22
        to_port = 22
        protocol = "tcp"
        cidr_blocks = [ "0.0.0.0/0" ]
    }
    ingress {
        description = "HTTP"
        from_port = 80
        to_port = 80
        protocol = "tcp"
        cidr_blocks = [ "0.0.0.0/0" ]
    }
}

resource "aws_security_group" "sg_backend" {
    description = "allow http access to flask backend"
    vpc_id = aws_vpc.my_vpc.id
    name = "sg_backend"
    ingress {
        from_port = 22
        to_port = 22
        protocol = "tcp"
        cidr_blocks = [ "0.0.0.0/0" ]
    }
    ingress {
        from_port = 8000
        to_port = 8000
        protocol = "tcp"
        cidr_blocks = [ "0.0.0.0/0" ]
    }
    egress {
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = [ "0.0.0.0/0" ]
    }
}

resource "aws_security_group" "sg_frontend" {
    description = "all http traffic to frontend"
    vpc_id = aws_vpc.my_vpc.id
    name = "sg_frontend"
    ingress {
        from_port = 22
        to_port = 22
        protocol = "tcp"
        cidr_blocks = [ "0.0.0.0/0" ]
    }
    ingress {
        from_port = 3000
        to_port = 3000
        protocol = "tcp"
        cidr_blocks = [ "0.0.0.0/0" ]
    }
    egress {
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = [ "0.0.0.0/0" ]
    }
}
#-------------------------------------------------------------------------------Instance
resource "aws_instance" "flask_server" {
    ami = var.ami
    instance_type = var.instance_type
    key_name = var.key_name
    vpc_security_group_ids = [ aws_security_group.sg_backend.id ]
    subnet_id = aws_subnet.public_subnet_1.id
    tags = {
      Name = "Flask-server"
    }

    user_data = file("${path.module}/install-flask.sh")


}

resource "aws_instance" "express_server" {
    ami =  var.ami
    instance_type = var.instance_type
    key_name = var.key_name
    vpc_security_group_ids = [ aws_security_group.sg_frontend.id ]
    subnet_id = aws_subnet.public_subnet_2.id
    tags = {
      Name = "Express-server"
    }

    user_data = templatefile("${path.module}/install-express.sh.tpl",{
        backend_ip = aws_instance.flask_server.public_ip
    })
  
}
#-------------------------------------------------------debug rendered template
resource "local_file" "debug_rendered_templatefile" {
    content = templatefile("${path.module}/install-express.sh.tpl", {
        backend_ip = aws_instance.flask_server.public_ip
    })
    filename = "${path.module}/rendered_userdata.sh"
  
}


