variable "location" {
  default = "South India"
}

# A name prefix for all your resources
variable "prefix" {
  default = "todo"
}

# VM username (like your computer's login name)
variable "admin_username" {
  default = "azureuser"
}

# VM password - CHANGE THIS to something strong!
variable "admin_password" {
  default     = "P@ssword1234!"
  sensitive   = true   # hides it from logs
}

# SQL Server admin name
variable "sql_admin" {
  default = "sqladmin"
}

# SQL Server password - CHANGE THIS!
variable "sql_password" {
  default     = "SqlP@ss1234!"
  sensitive   = true
}