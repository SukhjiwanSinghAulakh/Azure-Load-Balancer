# 🚀 Azure Load Balancer – Terraform Module

<p align="center">
  <img src="https://img.shields.io/badge/Terraform-Infrastructure%20as%20Code-7B42BC?style=for-the-badge&logo=terraform&logoColor=white" />
  <img src="https://img.shields.io/badge/Microsoft-Azure-0078D4?style=for-the-badge&logo=microsoftazure&logoColor=white" />
  <img src="https://img.shields.io/badge/Service-Load%20Balancer-0078D4?style=for-the-badge&logo=microsoftazure&logoColor=white" />
  <img src="https://img.shields.io/badge/SKU-Standard-success?style=for-the-badge" />
</p>

<p align="center">
  <b>Deploy Azure Standard Load Balancer using reusable Terraform modules.</b>
</p>

## 📌 Project Overview

This project provisions an **Azure Standard Internal Load Balancer** using Terraform.

The module supports configurable frontend IP configurations, backend address pools, health probes, and load-balancing rules.

### ✨ Features

- 🌐 Azure Standard Load Balancer.
- 🔒 Internal Load Balancer with private frontend IP.
- 📡 Multiple frontend IP configurations.
- 🖥️ Multiple backend address pools.
- ❤️ HTTP, HTTPS and TCP health probes.
- ⚖️ Configurable load-balancing rules.
- ♻️ Reusable Terraform module.
- 🏷️ Custom resource tags.
- 🔧 Environment-based configuration.

## 🏗️ Architecture

The internal Load Balancer is deployed inside the existing Mono Virtual Network.

| Component | Configuration |
|---|---|
| Load Balancer | `dev-lb-internal` |
| Resource Group | `dev-rg-india` |
| Region | East US |
| SKU | Standard |
| Type | Internal |
| Virtual Network | `dev-vnet-mono` |
| Frontend Subnet | `dev-subnet-mono-frontend` |
| Frontend Private IP | `10.1.1.10` |
| Backend Pool | `dev-lb-backend-pool` |
| Health Probe | HTTP / 8080 /health |
| Load Balancing Rule | TCP 8080 |

## 🗂️ Folder Structure

```text
Azure-Load-Balancer/
│
├── module/
│   └── Load-Balancer/
│       ├── main.tf
│       ├── data.tf
│       ├── variable.tf
│       └── output.tf
│
└── environments/
    └── dev/
        ├── main.tf
        ├── variable.tf
        └── terraform.tfvars
```

## 📋 Prerequisites

- ✅ Azure Subscription
- ✅ Terraform CLI
- ✅ Azure CLI
- ✅ Existing Azure Resource Group
- ✅ Existing Virtual Network
- ✅ Existing Frontend Subnet
- ✅ Backend VM or application infrastructure

## ⚙️ 1. Load Balancer Configuration

Add the following configuration to `terraform.tfvars`:

```hcl
load_balancers = {

  backend = {

    name                = "dev-lb-internal"
    resource_group_name = "dev-rg-india"
    location            = "East US"
    sku                 = "Standard"

    tags = {
      environment = "dev"
      project     = "mono"
      tier        = "internal"
    }

    frontend_ip_configurations = {

      internal = {
        name                          = "dev-lb-internal-frontend"
        subnet_name                   = "dev-subnet-mono-frontend"
        virtual_network_name          = "dev-vnet-mono"
        private_ip_address_allocation = "Static"
        private_ip_address            = "10.1.1.10"
      }

    }

    backend_address_pools = {

      app = {
        name = "dev-lb-backend-pool"
      }

    }

    probes = {

      http = {
        name                = "dev-backend-probe"
        protocol            = "Http"
        port                = 8080
        request_path        = "/health"
        interval_in_seconds = 15
        number_of_probes    = 2
      }

    }

    rules = {

      http = {
        name             = "dev-backend-rule"
        protocol         = "Tcp"
        frontend_port    = 8080
        backend_port     = 8080
        frontend_ip_name = "dev-lb-internal-frontend"
        backend_pool_key = "app"
        probe_key        = "http"
      }

    }

  }

}
```

## 🌐 2. Frontend IP Configuration

The frontend configuration uses a static private IP address from the existing Mono frontend subnet.

```hcl
frontend_ip_configurations = {

  internal = {
    name                          = "dev-lb-internal-frontend"
    subnet_name                   = "dev-subnet-mono-frontend"
    virtual_network_name          = "dev-vnet-mono"
    private_ip_address_allocation = "Static"
    private_ip_address            = "10.1.1.10"
  }

}
```

**Purpose:**
- Provides a private IP endpoint.
- Keeps application traffic inside the virtual network.
- Allows internal clients to access backend applications through the Load Balancer.

## 🖥️ 3. Backend Address Pool

```hcl
backend_address_pools = {

  app = {
    name = "dev-lb-backend-pool"
  }

}
```

Backend VMs or NIC IP configurations can be associated with this pool to receive traffic from the Load Balancer.

## ❤️ 4. Health Probe Configuration

```hcl
probes = {

  http = {
    name                = "dev-backend-probe"
    protocol            = "Http"
    port                = 8080
    request_path        = "/health"
    interval_in_seconds = 15
    number_of_probes    = 2
  }

}
```

**Purpose:**

- Checks backend application health.
- Sends HTTP health requests to `/health`.
- Identifies healthy backend instances.
- Helps prevent traffic from being sent to unhealthy instances.

## ⚖️ 5. Load Balancing Rule

```hcl
rules = {

  http = {
    name             = "dev-backend-rule"
    protocol         = "Tcp"
    frontend_port    = 8080
    backend_port     = 8080
    frontend_ip_name = "dev-lb-internal-frontend"
    backend_pool_key = "app"
    probe_key        = "http"
  }

}
```

**Purpose:**

- Listens on frontend TCP port 8080.
- Forwards traffic to backend port 8080.
- Uses the configured backend address pool.
- Uses the HTTP health probe to determine backend health.

## 🔗 6. Environment Module Call

In `environments/dev/main.tf`:

```hcl
module "load_balancer" {
  source = "../../module/Load-Balancer"

  load_balancers = var.load_balancers
}
```

Update the module source path according to your actual folder name.

## 🚀 7. Terraform Deployment

### 🔑 Azure Authentication

```bash
az login
```

### 🎯 Select Subscription

```bash
az account set --subscription "<SUBSCRIPTION_ID>"
```

### ⚙️ Initialize Terraform

```bash
terraform init
```

### 🧹 Format Terraform Files

```bash
terraform fmt -recursive
```

### 🔍 Validate Configuration

```bash
terraform validate
```

### 📋 Review Deployment Plan

```bash
terraform plan
```

### 🚀 Deploy Infrastructure

```bash
terraform apply
```

## 🔎 8. Verify Load Balancer

```bash
az network lb show \
  --name dev-lb-internal \
  --resource-group dev-rg-india \
  --output table
```

List frontend IP configurations:

```bash
az network lb frontend-ip list \
  --lb-name dev-lb-internal \
  --resource-group dev-rg-india \
  --output table
```

List backend pools:

```bash
az network lb address-pool list \
  --lb-name dev-lb-internal \
  --resource-group dev-rg-india \
  --output table
```

## 🛡️ Important Notes

- 🔹 Standard Load Balancer supports production workloads.
- 🔹 Internal Load Balancer uses a private frontend IP.
- 🔹 Static frontend IP must belong to the selected subnet address range.
- 🔹 Backend VMs or NICs must be associated with the backend pool.
- 🔹 Health probe endpoint `/health` must respond successfully.
- 🔹 NSG rules must allow the required frontend and backend traffic.
- 🔹 Load Balancer does not automatically create backend VM associations unless configured separately.
- 🔹 Frontend IP `10.1.1.10` must be available and not assigned to another resource.

## 🧰 Technologies Used

| Technology | Purpose |
|---|---|
| ☁️ Microsoft Azure | Cloud Infrastructure |
| 🏗️ Terraform | Infrastructure as Code |
| ⚖️ Azure Load Balancer | Traffic Distribution |
| 🌐 Azure Virtual Network | Network Isolation |
| 📡 Azure Subnet | Internal Frontend |
| ❤️ Health Probe | Backend Health Monitoring |

## 👨‍💻 Author

**Sukhjiwan Singh**

🔗 [GitHub Profile](https://github.com/SukhjiwanSinghAulakh)

⭐ If you find this project useful, please consider giving it a star!
