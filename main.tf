// This is the code for creating a VPC in AWS using Terraform
resource "aws_vpc" "my_vpc" {
  cidr_block           = "172.120.0.0/16" // class B 65536 IPs
  enable_dns_hostnames = true
  enable_dns_support   = true
  instance_tenancy     = "default"
  tags = {
    Name       = "utc_Vpc"
    env        = "Dev"
    app-name   = "utc"
    Team       = "wdp"
    created_by = "Estha"

  }
}

// Internet Gateway creation
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.my_vpc.id

  tags = {
    Name = "utc-IGW"
  }
}

// Public Subnet creation
resource "aws_subnet" "public1" {
  vpc_id                  = aws_vpc.my_vpc.id
  cidr_block              = "172.120.1.0/24" // class C 256 IPs
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "utc-public-Sub1"
  }
}

resource "aws_subnet" "public2" {
  vpc_id                  = aws_vpc.my_vpc.id
  cidr_block              = "172.120.2.0/24" // class C 256 IPs
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = true

  tags = {
    Name = "utc-public-Sub2"
  }
  depends_on = [aws_vpc.my_vpc] #Dependancy
}

// Private Subnet creation
resource "aws_subnet" "private1" {
  vpc_id            = aws_vpc.my_vpc.id
  cidr_block        = "172.120.3.0/24" // class C 256 IPs
  availability_zone = "us-east-1a"

  tags = {
    Name = "utc-private-Sub1"
  }
}

resource "aws_subnet" "private2" {
  vpc_id            = aws_vpc.my_vpc.id
  cidr_block        = "172.120.4.0/24" // class C 256 IPs
  availability_zone = "us-east-1b"

  tags = {
    Name = "utc-private-Sub2"
  }
}

//Nat gateway
resource "aws_eip" "eip" {

}
resource "aws_nat_gateway" "utc-nat" {
  allocation_id = aws_eip.eip.id
  subnet_id     = aws_subnet.public1.id
  tags = {
    Name = "utc-NAT"
  }
}

//Route Table for Private Subnets
resource "aws_route_table" "rtprivate" {
  vpc_id = aws_vpc.my_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_nat_gateway.utc-nat.id
  }
}

//Route Table for Public Subnets
resource "aws_route_table" "rtpublic" {
  vpc_id = aws_vpc.my_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
}

//Route table association Public
resource "aws_route_table_association" "rta1" {
  subnet_id      = aws_subnet.public1.id
  route_table_id = aws_route_table.rtpublic.id
}
resource "aws_route_table_association" "rta2" {
  subnet_id      = aws_subnet.public2.id
  route_table_id = aws_route_table.rtpublic.id
}

//Route table association Private
resource "aws_route_table_association" "rta3" {
  subnet_id      = aws_subnet.private1.id
  route_table_id = aws_route_table.rtprivate.id
}
resource "aws_route_table_association" "rta4" {
  subnet_id      = aws_subnet.private2.id
  route_table_id = aws_route_table.rtprivate.id
}


