data "aws_region" "current" {}

resource "aws_vpc_endpoint" "ssm_parameter_store_endpoint" {
  vpc_id             = aws_vpc.main.id
  service_name       = "com.amazonaws.${data.aws_region.current.name}.ssm"
  subnet_ids         = [aws_subnet.private_subnet, aws_subnet.secure_subnet]
  security_group_ids = [aws_security_group.ssm_endpoint_sg.id]

  private_dns_enabled = true

  tags = {
    Name = "vpc endpoint for parameter store"
  }

  depends_on = [aws_ssm_parameter.app_db_admin_username, aws_ssm_parameter.app_db_admin_password, aws_ssm_parameter.app_db_user_username, aws_ssm_parameter.app_db_user_password]
}
