terraform {
  required_version = ">= 1.6"
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}
provider "azurerm" {
  features {}
}
variable "location" {
  type = string
  default = "eastus"
}
variable "image" {
  type = string
  description = "Public container image, preferably pinned by digest"
}
resource "azurerm_resource_group" "lab" {
  name = "rg-devops-reliability-lab"
  location = var.location
}
resource "azurerm_container_app_environment" "lab" {
  name = "cae-reliability-lab"
  location = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
}
resource "azurerm_container_app" "api" {
  name = "reliability-api"
  container_app_environment_id = azurerm_container_app_environment.lab.id
  resource_group_name = azurerm_resource_group.lab.name
  revision_mode = "Single"
  template {
    min_replicas = 1
    max_replicas = 2
    container {
      name = "api"
      image = var.image
      cpu = 0.25
      memory = "0.5Gi"
      liveness_probe {
        transport = "HTTP"
        port = 8080
        path = "/health"
      }
      readiness_probe {
        transport = "HTTP"
        port = 8080
        path = "/ready"
      }
    }
  }
  ingress {
    external_enabled = true
    target_port = 8080
    traffic_weight {
      latest_revision = true
      percentage = 100
    }
  }
}
output "url" {
  value = "https://${azurerm_container_app.api.ingress[0].fqdn}"
}
