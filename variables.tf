variable "rds_admin_creds" {
  description = "Map containing the admin credentials for db"
  type        = map(string)
  sensitive   = true
}

variable "rds_user" {
  description = "Map containing the user credentials for db"
  type        = map(string)
  sensitive   = true
}
