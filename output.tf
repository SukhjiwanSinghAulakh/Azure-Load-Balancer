
output "load_balancer_ids" {
  value = {
    for key, lb in azurerm_lb.lb :
    key => lb.id
  }
}

output "load_balancer_frontend_ip" {
  value = {
    for key, lb in azurerm_lb.lb :
    key => {
      for frontend in lb.frontend_ip_configuration :
      frontend.name => frontend.private_ip_address
    }
  }
}

output "backend_address_pool_ids" {
  value = {
    for key, pool in azurerm_lb_backend_address_pool.pool :
    key => pool.id
  }
}
