resource "azurerm_monitor_action_group" "email" {
  name                = "ag-${var.project}"
  resource_group_name = azurerm_resource_group.rg.name
  short_name          = "hotelalert"

  email_receiver {
    name                    = "owner"
    email_address           = var.alert_email
    use_common_alert_schema = true
  }
}

locals {
  simple_alerts = {
    latency = {
      metric      = "ResponseTime"
      aggregation = "Average"
      threshold   = 1000
      description = "Average response time above 1000 ms for 5 minutes"
    }
    restarts = {
      metric      = "RestartCount"
      aggregation = "Total"
      threshold   = 0
      description = "Container restarted"
    }
    cpu = {
      metric      = "UsageNanoCores"
      aggregation = "Average"
      threshold   = 200000000
      description = "CPU above 80 percent of the 0.25 core limit"
    }
    memory = {
      metric      = "WorkingSetBytes"
      aggregation = "Average"
      threshold   = 400000000
      description = "Memory above about 80 percent of the 0.5 GiB limit"
    }
  }
}

resource "azurerm_monitor_metric_alert" "simple" {
  for_each            = local.simple_alerts
  name                = "alert-${var.project}-${each.key}"
  resource_group_name = azurerm_resource_group.rg.name
  scopes              = [azurerm_container_app.app.id]
  description         = each.value.description
  severity            = 2
  frequency           = "PT1M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Microsoft.App/containerApps"
    metric_name      = each.value.metric
    aggregation      = each.value.aggregation
    operator         = "GreaterThan"
    threshold        = each.value.threshold
  }

  action {
    action_group_id = azurerm_monitor_action_group.email.id
  }
}

resource "azurerm_monitor_metric_alert" "errors" {
  name                = "alert-${var.project}-5xx"
  resource_group_name = azurerm_resource_group.rg.name
  scopes              = [azurerm_container_app.app.id]
  description         = "Server errors (5xx) returned to users"
  severity            = 1
  frequency           = "PT1M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Microsoft.App/containerApps"
    metric_name      = "Requests"
    aggregation      = "Total"
    operator         = "GreaterThan"
    threshold        = 0

    dimension {
      name     = "statusCodeCategory"
      operator = "Include"
      values   = ["5xx"]
    }
  }

  action {
    action_group_id = azurerm_monitor_action_group.email.id
  }
}

locals {
  tiles = [
    { title = "Requests by status class", metric = "Requests", agg = 1, group = true },
    { title = "Response time (ms)", metric = "ResponseTime", agg = 4, group = false },
    { title = "CPU (nanocores)", metric = "UsageNanoCores", agg = 4, group = false },
    { title = "Memory (bytes)", metric = "WorkingSetBytes", agg = 4, group = false },
    { title = "Replicas", metric = "Replicas", agg = 4, group = false },
    { title = "Restarts", metric = "RestartCount", agg = 1, group = false },
  ]
}

resource "azurerm_portal_dashboard" "app" {
  name                = "dash-${var.project}"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  tags                = { hidden-title = "Hotel app monitoring" }

  dashboard_properties = jsonencode({
    lenses = {
      "0" = {
        order = 0
        parts = {
          for i, t in local.tiles : tostring(i) => {
            position = {
              x       = (i % 2) * 6
              y       = floor(i / 2) * 4
              colSpan = 6
              rowSpan = 4
            }
            metadata = {
              type = "Extension/HubsExtension/PartType/MonitorChartPart"
              inputs = [
                { name = "options", isOptional = true },
                { name = "sharedTimeRange", isOptional = true },
              ]
              settings = {
                content = {
                  options = {
                    chart = merge(
                      {
                        metrics = [{
                          resourceMetadata    = { id = azurerm_container_app.app.id }
                          name                = t.metric
                          aggregationType     = t.agg
                          namespace           = "microsoft.app/containerapps"
                          metricVisualization = { displayName = t.title }
                        }]
                        title         = t.title
                        titleKind     = 2
                        visualization = { chartType = 2 }
                      },
                      t.group ? { grouping = { dimension = "statusCodeCategory", sort = 2, top = 10 } } : {}
                    )
                  }
                }
              }
            }
          }
        }
      }
    }
    metadata = { model = {} }
  })
}