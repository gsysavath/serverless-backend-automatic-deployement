#Security group for the backend apis/lambda functions
resource "aws_security_group" "backend_lambda_sg" {
  name        = "App-sg-backend-lambda"
  description = "Security group for backend lambdas"
  vpc_id      = aws_vpc.main.id
  tags = {
    Name = "sg-backend-lambda"
  }
}

#Allows all traffic to the private subnet from public and secure subnets
resource "aws_security_group_rule" "private_subnet_inbound" {
  type              = "ingress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["10.0.0.48/28", "10.0.0.16/28"]
  security_group_id = aws_security_group.backend_lambda_sg.id
}

#Allows all traffic from the private subnet to the public and secure subnets
resource "aws_security_group_rule" "private_subnet_outbound" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["10.0.0.48/28", "10.0.0.16/28"]
  security_group_id = aws_security_group.backend_lambda_sg.id
}


#Security group for db resources 
resource "aws_security_group" "db_sg" {
  name        = "App-sg-db"
  description = "Security group for secure dbs"
  vpc_id      = aws_vpc.main.id
  tags = {
    Name = "db-sg"
  }
}

#Allows all traffic to the secure subnet from the private subnet 
resource "aws_security_group_rule" "secure_subnet_inbound" {
  type              = "ingress"
  from_port         = 3306
  to_port           = 3306
  protocol          = "tcp"
  cidr_blocks       = ["10.0.0.0/28", "10.0.0.32/28", "10.0.0.16/28"]
  security_group_id = aws_security_group.db_sg.id
}

#Allows all traffic from the secure subnet to the private subnet
resource "aws_security_group_rule" "secure_subnet_outbound" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["10.0.0.0/28", "10.0.0.32/28", "10.0.0.16/28"]
  security_group_id = aws_security_group.db_sg.id
}

#Security group for vpc endpoint for ssm ps to private subnets 
resource "aws_security_group" "ssm_endpoint_sg" {
  vpc_id = aws_vpc.main.id
  name   = "App-sg-ssm-endpoint"

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/28", "10.0.0.16/28"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "sg-parameter-store-ssm-vpc-endpoint"
  }
}

#sg for initialization lambda
resource "aws_security_group" "init_function_sg" {
  vpc_id      = aws_vpc.main.id
  name        = "App-sg-init-lambda"
  description = "security group for the rds setup lambda"

  egress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.16/28", ]
  }

  egress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.16/28", "10.0.0.32/28"]
  }
}
