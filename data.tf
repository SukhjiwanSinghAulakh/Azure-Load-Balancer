
data "azurerm_resource_group" "rg" {
  for_each = var.load_balancers

  name = each.value.resource_group_name
}

data "azurerm_public_ip" "public_ip" {
  for_each = {
    for item in flatten([
      for lb_key, lb in var.load_balancers : [
        for frontend_key, frontend in lb.frontend_ip_configurations : {
          key             = "${lb_key}-${frontend_key}"
          name            = frontend.public_ip_name
          resource_group  = lb.resource_group_name
        } if try(frontend.public_ip_name, null) != null
      ]
    ]) : item.key => item
  }

  name                = each.value.name
  resource_group_name = each.value.resource_group
}

data "azurerm_subnet" "subnet" {
  for_each = {
    for item in flatten([
      for lb_key, lb in var.load_balancers : [
        for frontend_key, frontend in lb.frontend_ip_configurations : {
          key             = "${lb_key}-${frontend_key}"
          name            = frontend.subnet_name
          resource_group  = lb.resource_group_name
          vnet_name       = var.load_balancers[lb_key].name
        } if try(frontend.subnet_name, null) != null
      ]
    ]) : item.key => item
  }

  name                 = each.value.name
  virtual_network_name = each.value.vnet_name
  resource_group_name  = each.value.resource_group
}
