resource "azurerm_lb" "lb" {
  for_each = var.load_balancers

  name                = each.value.name
  resource_group_name = data.azurerm_resource_group.rg[each.key].name
  location            = each.value.location
  sku                 = each.value.sku

  dynamic "frontend_ip_configuration" {
    for_each = each.value.frontend_ip_configurations

    content {
      name = frontend_ip_configuration.value.name

      public_ip_address_id = try(
        data.azurerm_public_ip.public_ip["${each.key}-${frontend_ip_configuration.key}"].id,
        null
      )

      subnet_id = try(
        data.azurerm_subnet.subnet["${each.key}-${frontend_ip_configuration.key}"].id,
        null
      )

      private_ip_address_allocation = try(
        frontend_ip_configuration.value.private_ip_address_allocation,
        null
      )

      private_ip_address = try(
        frontend_ip_configuration.value.private_ip_address,
        null
      )
    }
  }

  tags = each.value.tags
}

resource "azurerm_lb_backend_address_pool" "pool" {
  for_each = {
    for item in flatten([
      for lb_key, lb in var.load_balancers : [
        for pool_key, pool in lb.backend_address_pools : {
          key             = "${lb_key}-${pool_key}"
          name            = pool.name
          loadbalancer_id = azurerm_lb.lb[lb_key].id
        }
      ]
    ]) : item.key => item
  }

  name            = each.value.name
  loadbalancer_id = each.value.loadbalancer_id
}

resource "azurerm_lb_probe" "probe" {
  for_each = {
    for item in flatten([
      for lb_key, lb in var.load_balancers : [
        for probe_key, probe in lb.probes : {
          key             = "${lb_key}-${probe_key}"
          name            = probe.name
          protocol        = probe.protocol
          port            = probe.port
          request_path    = probe.request_path
          interval_in_seconds = probe.interval_in_seconds
          number_of_probes = probe.number_of_probes
          loadbalancer_id = azurerm_lb.lb[lb_key].id
        }
      ]
    ]) : item.key => item
  }

  name                = each.value.name
  loadbalancer_id     = each.value.loadbalancer_id
  protocol            = each.value.protocol
  port                = each.value.port
  request_path        = each.value.request_path
  interval_in_seconds = each.value.interval_in_seconds
  number_of_probes    = each.value.number_of_probes
}

resource "azurerm_lb_rule" "rule" {
  for_each = {
    for item in flatten([
      for lb_key, lb in var.load_balancers : [
        for rule_key, rule in lb.rules : {
          key                 = "${lb_key}-${rule_key}"
          name                = rule.name
          protocol            = rule.protocol
          frontend_port       = rule.frontend_port
          backend_port        = rule.backend_port
          frontend_ip_name    = rule.frontend_ip_name
          backend_pool_key    = rule.backend_pool_key
          probe_key           = rule.probe_key
          enable_floating_ip  = rule.enable_floating_ip
          load_distribution   = rule.load_distribution
          idle_timeout        = rule.idle_timeout
          loadbalancer_id     = azurerm_lb.lb[lb_key].id
        }
      ]
    ]) : item.key => item
  }

  name                           = each.value.name
  loadbalancer_id                = each.value.loadbalancer_id
  protocol                       = each.value.protocol
  frontend_port                  = each.value.frontend_port
  backend_port                   = each.value.backend_port
  frontend_ip_configuration_name = each.value.frontend_ip_name

  backend_address_pool_ids = [
    azurerm_lb_backend_address_pool.pool["${split("-", each.key)[0]}-${each.value.backend_pool_key}"].id
  ]

  probe_id = each.value.probe_key == null ? null : azurerm_lb_probe.probe["${split("-", each.key)[0]}-${each.value.probe_key}"].id

  
  load_distribution  = each.value.load_distribution
  idle_timeout_in_minutes = each.value.idle_timeout
}

resource "azurerm_lb_nat_rule" "nat" {
  for_each = {
    for item in flatten([
      for lb_key, lb in var.load_balancers : [
        for nat_key, nat in lb.nat_rules : {
          key             = "${lb_key}-${nat_key}"
          name            = nat.name
          protocol        = nat.protocol
          frontend_port   = nat.frontend_port
          backend_port    = nat.backend_port
          frontend_ip_name = nat.frontend_ip_name
          loadbalancer_id = azurerm_lb.lb[lb_key].id
        }
      ]
    ]) : item.key => item
  }

  name                           = each.value.name
  resource_group_name            = var.load_balancers[split("-", each.key)[0]].resource_group_name
  loadbalancer_id                = each.value.loadbalancer_id
  protocol                       = each.value.protocol
  frontend_port                  = each.value.frontend_port
  backend_port                   = each.value.backend_port
  frontend_ip_configuration_name = each.value.frontend_ip_name
}
