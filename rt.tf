#Public route table
resource "aws_route_table" "app_rt_public" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.app_igw.id
  }
  tags = {
    Name = "app-rt-public"
  }
}

#Public subnet rt association 
resource "aws_route_table_association" "app_assoc_rt_public" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.app_rt_public.id
}

#Private route table 
resource "aws_route_table" "app_rt_private" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "app-rt-private"
  }
}

#Private subnet rt association 
resource "aws_route_table_association" "app_assoc_rt_private" {
  subnet_id      = aws_subnet.private_subnet.id
  route_table_id = aws_route_table.app_rt_private.id
}

#Secure resources route table 
resource "aws_route_table" "app_rt_secure" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "app-rt-secure"
  }
}

#Secure resource route table assoc 
resource "aws_route_table_association" "app_assoc_rt_secure" {
  subnet_id      = aws_subnet.secure_subnet.id
  route_table_id = aws_route_table.app_rt_secure.id
}

resource "aws_route_table_association" "app_assoc_rt_secure2" {
  subnet_id      = aws_subnet.secure_subnet2.id
  route_table_id = aws_route_table.app_rt_secure.id
}
