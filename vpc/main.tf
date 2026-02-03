resource "aws_vpc" "vpc" {
  cidr_block = "100.0.0.0/25"
}

resource "aws_subnet" "pub-sub" {
  vpc_id     = aws_vpc.vpc.id
  cidr_block = "100.0.0.0/26"

  tags = {
    Name = "public-subnet"
  }
}

resource "aws_subnet" "pri-sub" {
  vpc_id     = aws_vpc.vpc.id
  cidr_block = "100.0.0.64/26"

  tags = {
    Name = "private-subnet"
  }
}

resource "aws_route_table" "pub-route" {
  vpc_id = aws_vpc.vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "public-route"
  }
}

resource "aws_route_table_association" "a" {
  subnet_id      = aws_subnet.pub-sub.id
  route_table_id = aws_route_table.pub-route.id
}

resource "aws_route_table" "pri-route" {
  vpc_id = aws_vpc.vpc.id

 # route {
  #  cidr_block = "10.0.1.0/24"
   # gateway_id = aws_internet_gateway.example.id
  #}

  tags = {
    Name = "private-route"
  }
}

resource "aws_route_table_association" "b" {
  subnet_id      = aws_subnet.pri-sub.id
  route_table_id = aws_route_table.pri-route.id
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.vpc.id

  tags = {
    Name = "IGW"
  }
}
resource "aws_eip" "nat_eip" {
  domain = "vpc"
}
resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.pub-sub.id

  tags = {
    Name = "nat-gateway"
  }
}
resource "aws_route" "private_nat_route" {
  route_table_id         = aws_route_table.pri-route.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat.id
}