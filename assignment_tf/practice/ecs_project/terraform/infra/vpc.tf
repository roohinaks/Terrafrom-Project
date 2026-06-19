resource "aws_vpc" "main" {
  cidr_block = var.cidr_block

}

resource "aws_subnet" "public_subnet_1" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "${var.region}a"
  map_public_ip_on_launch = true
}

resource "aws_subnet" "public_subnet_2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "${var.region}b"
  map_public_ip_on_launch = true

}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
}

resource "aws_route_table" "rtw" {
  vpc_id = aws_vpc.main.id
}

resource "aws_route" "internet" {
  route_table_id         = aws_route_table.rtw.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id

}

resource "aws_route_table_association" "rtassoc-1" {
  subnet_id = aws_subnet.public_subnet_1.id
  route_table_id = aws_route_table.rtw.id
  
}

resource "aws_route_table_association" "rtassoc-2" {
  subnet_id = aws_subnet.public_subnet_2.id
  route_table_id = aws_route_table.rtw.id
  
}