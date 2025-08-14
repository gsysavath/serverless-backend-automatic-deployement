resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/26"

  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "app-main"
  }
}

#Internet Gateway 
resource "aws_internet_gateway" "app-igw" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "app-igw"
  }
}

#Subnets
resource "aws_subnet" "public-subnet" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.0.48/28"
  availability_zone = "us-west-1a"

  tags = {
    Name = "external-facing-resources"
  }
}

resource "aws_subnet" "private-subnet" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.0.0/28"
  availability_zone       = "us-west-1a"
  map_public_ip_on_launch = false

  tags = {
    Name = "internal-facing-resources"
  }
}

resource "aws_subnet" "secure-subnet" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.0.16/28"
  availability_zone       = "us-west-1a"
  map_public_ip_on_launch = false

  tags = {
    Name = "secure-resources"
  }
}

resource "aws_subnet" "secure-subnet2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.0.32/28"
  availability_zone       = "us-west-1b"
  map_public_ip_on_launch = false

  tags = {
    Name = "secure-resources2"
  }
}

#subnet group for multi_AZ deployement used by RDS 
resource "aws_db_subnet_group" "secure-subnet-group" {
  name = "secure-subnet-group"
  subnet_ids = [
    aws_subnet.secure-subnet.id,
    aws_subnet.secure-subnet2.id
  ]

  tags = {
    Name = "secure-subnet-group"
  }
}

