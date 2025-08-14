#Public route table
resource "aws_route_table" "app-rt-public" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.app-igw.id
  }
  tags = {
    Name = "app-rt-public"
  }
}

#Public subnet rt association 
resource "aws_route_table_association" "app-assoc-rt-public" {
  subnet_id      = aws_subnet.public-subnet.id
  route_table_id = aws_route_table.app-rt-public.id
}

#Private route table 
resource "aws_route_table" "app-rt-private" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "app-rt-private"
  }
}

#Private subnet rt association 
resource "aws_route_table_association" "app-assoc-rt-private" {
  subnet_id      = aws_subnet.private-subnet.id
  route_table_id = aws_route_table.app-rt-private.id
}

#Secure resources route table 
resource "aws_route_table" "app-rt-secure" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "app-rt-secure"
  }
}

#Secure resource route table assoc 
resource "aws_route_table_association" "app-assoc-rt-secure" {
  subnet_id      = aws_subnet.secure-subnet.id
  route_table_id = aws_route_table.app-rt-secure.id
}

resource "aws_route_table_association" "app-assoc-rt-secure2" {
  subnet_id      = aws_subnet.secure-subnet2.id
  route_table_id = aws_route_table.app-rt-secure.id
}
