terraform {
  required_providers {
    external = {
      source = "hashicorp/external"
    }
    scaleway = {
      source = "terraform-providers/scaleway"
    }
  }
  required_version = ">= 0.13"
}
