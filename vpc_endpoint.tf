data "aws_region" "current" {}

locals {
  ssm_endpoints = [
    "ssm",
    "kms"
  ]
}

resource "aws_vpc_endpoint" "ssm_parameter_store_endpoint" {
  for_each           = toset(local.ssm_endpoints)
  vpc_id             = aws_vpc.main.id
  vpc_endpoint_type  = "Interface"
  service_name       = "com.amazonaws.${data.aws_region.current.name}.${each.key}"
  subnet_ids         = [aws_subnet.secure_subnet.id]
  security_group_ids = [aws_security_group.ssm_endpoint_sg.id]

  private_dns_enabled = true

  tags = {
    Name = "vpc endpoint for parameter store"
  }

  depends_on = [aws_ssm_parameter.app_db_admin_username, aws_ssm_parameter.app_db_admin_password, aws_ssm_parameter.app_db_user_username, aws_ssm_parameter.app_db_user_password]
}
