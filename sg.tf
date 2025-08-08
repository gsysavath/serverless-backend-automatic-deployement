#Security group for the backend apis/lambda functions
resource "aws_security_group" "backend-lambda-sg" {
  name        = "App-sg-backend-lambda"
  description = "Security group for backend lambdas"
  vpc_id      = aws_vpc.main.id
  tags = {
    Name = "sg-backend-lambda"
  }
}

#Allows all traffic to the private subnet from public subnet
resource "aws_security_group_rule" "private-subnet-inbound" {
  type              = "ingress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["10.0.0.16/28"]
  security_group_id = "backend-lambda-sg"
}

resource "aws_security_group_rule" "private-subnet-outbound" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["10.0.0.16/28"]
  security_group_id = "backend-lambda-sg"
}

