resource "aws_ssm_parameter" "app_db_admin_username" {
  name        = "/app/db-admin-username"
  description = "Username for admin access to aurora instance"
  type        = "SecureString"
  value       = var.rds_admin_creds.username
  key_id      = "alias/aws/ssm" #Replace with own KMS key if possible
}

resource "aws_ssm_parameter" "app_db_admin_password" {
  name        = "/app/db-admin-password"
  description = "Password for admin access to aurora instance"
  type        = "SecureString"
  value       = var.rds_admin_creds.password
  key_id      = "alias/aws/ssm" #Replace with own KMS key if possible
}

resource "aws_ssm_parameter" "app_db_user_username" {
  name        = "/app/db-user-username"
  description = "Username for basic access to aurora instance"
  type        = "SecureString"
  value       = var.rds_user.username
  key_id      = "alias/aws/ssm" #Replace with own KMS key if possible
}

resource "aws_ssm_parameter" "app_db_user_password" {
  name        = "/app/db-user-password"
  description = "Password for basic access to aurora instance"
  type        = "SecureString"
  value       = var.rds_user.password
  key_id      = "alias/aws/ssm" #Replace with own KMS key if possible
}

resource "aws_ssm_parameter" "app_db_uri" {
  name        = "/app/db-uri"
  description = "URI for aurora instance"
  type        = "String"
  value       = aws_rds_cluster.aurora_cluster.endpoint
}
