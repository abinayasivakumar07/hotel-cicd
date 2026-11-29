output "acr_name" {
  value = azurerm_container_registry.acr.name
}

output "acr_login_server" {
  value = azurerm_container_registry.acr.login_server
}
output "key_vault_name" {
  value = azurerm_key_vault.kv.name
}

output "postgres_host" {
  value = azurerm_postgresql_flexible_server.db.fqdn
}