# After Terraform finishes, it will PRINT these values for you

output "frontend_public_ip" {
  description = "Open this IP in your browser to see the React app"
  value       = azurerm_public_ip.frontend_ip.ip_address
}

output "backend_public_ip" {
  description = "Your Python backend lives here"
  value       = azurerm_public_ip.backend_ip.ip_address
}

# output "sql_server_fqdn" {
#  description = "Your database connection address"
#  value       = azurerm_mssql_server.sql_server.fully_qualified_domain_name
#}