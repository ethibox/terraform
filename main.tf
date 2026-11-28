terraform {
  required_version = ">= 0.14.0"
  required_providers {
    openstack = {
      source  = "terraform-provider-openstack/openstack"
      version = "~> 1.53.0"
    }
  }
}

provider "openstack" {
  alias       = "infomaniak"
  use_octavia = true
}

provider "openstack" {
  alias       = "ovh"
  use_octavia = true
}
