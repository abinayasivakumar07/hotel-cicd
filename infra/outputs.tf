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
output "app_url" {
  value = "https://${azurerm_container_app.app.ingress[0].fqdn}"
}
output "dashboard_name" {
  value = azurerm_portal_dashboard.app.name
}