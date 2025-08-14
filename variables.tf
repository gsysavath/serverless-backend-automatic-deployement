variable "rds_creds" {
  description = "Map containing the credentials"
  type        = map(string)
  default = {
    username = ""
    password = ""
  }
  sensitive = true
}

