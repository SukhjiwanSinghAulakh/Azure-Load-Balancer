variable "load_balancers" {
  description = "Azure Load Balancer configuration"

  type = map(object({

    name                = string
    resource_group_name = string
    location            = string
    sku                 = optional(string, "Standard")
    tags                = optional(map(string), {})

    frontend_ip_configurations = map(object({
      name                           = string
      public_ip_name                 = optional(string)
      subnet_name                    = optional(string)
      private_ip_address_allocation  = optional(string)
      private_ip_address             = optional(string)
    }))

    backend_address_pools = map(object({
      name = string
    }))

    probes = optional(map(object({
      name                = string
      protocol            = string
      port                = number
      request_path        = optional(string)
      interval_in_seconds = optional(number, 15)
      number_of_probes    = optional(number, 2)
    })), {})

    rules = optional(map(object({
      name               = string
      protocol           = string
      frontend_port      = number
      backend_port       = number
      frontend_ip_name   = string
      backend_pool_key   = string
      probe_key          = optional(string)
      enable_floating_ip = optional(bool, false)
      load_distribution  = optional(string, "Default")
      idle_timeout       = optional(number, 4)
    })), {})

    nat_rules = optional(map(object({
      name             = string
      protocol         = string
      frontend_port    = number
      backend_port     = number
      frontend_ip_name = string
    })), {})
  }))
}
