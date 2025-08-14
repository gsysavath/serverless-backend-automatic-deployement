#Security group for the backend apis/lambda functions
resource "aws_security_group" "backend-lambda-sg" {
  name        = "App-sg-backend-lambda"
  description = "Security group for backend lambdas"
  vpc_id      = aws_vpc.main.id
  tags = {
    Name = "sg-backend-lambda"
  }
}

#Allows all traffic to the private subnet from public and secure subnets
resource "aws_security_group_rule" "private-subnet-inbound" {
  type              = "ingress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["10.0.0.48/28", "10.0.0.16/28"]
  security_group_id = aws_security_group.backend-lambda-sg.id
}

#Allows all traffic from the private subnet to the public and secure subnets
resource "aws_security_group_rule" "private-subnet-outbound" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["10.0.0.48/28", "10.0.0.16/28"]
  security_group_id = aws_security_group.backend-lambda-sg.id
}


#Security group for db resources 
resource "aws_security_group" "db-sg" {
  name        = "App-sg-db"
  description = "Security group for secure dbs"
  vpc_id      = aws_vpc.main.id
  tags = {
    Name = "db-sg"
  }
}

#Allows all traffic to the secure subnet from the private subnet 
resource "aws_security_group_rule" "secure-subnet-inbound" {
  type              = "ingress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["10.0.0.0/28", "10.0.0.32/28"]
  security_group_id = aws_security_group.db-sg.id
}

#Allows all traffic from the secure subnet to the private subnet
resource "aws_security_group_rule" "secure-subnet-outbound" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["10.0.0.0/28", "10.0.0.32/28"]
  security_group_id = aws_security_group.db-sg.id
}
