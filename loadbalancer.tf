locals {
  ports = { http = 80, https = 443 }
}

resource "openstack_networking_network_v2" "lb_network" {
  name = "lb_network"
}

resource "openstack_networking_subnet_v2" "lb_subnet" {
  name       = "lb_subnet"
  cidr       = "10.1.0.0/16"
  network_id = openstack_networking_network_v2.lb_network.id
}

resource "openstack_lb_loadbalancer_v2" "lb_1" {
  name           = "lb_1"
  vip_network_id = openstack_networking_network_v2.lb_network.id
  vip_subnet_id  = openstack_networking_subnet_v2.lb_subnet.id
}

resource "openstack_lb_pool_v2" "pool" {
  for_each        = local.ports
  name            = "${each.key}_pool"
  protocol        = "PROXYV2"
  lb_method       = "ROUND_ROBIN"
  loadbalancer_id = openstack_lb_loadbalancer_v2.lb_1.id
}

resource "openstack_lb_listener_v2" "listener" {
  for_each        = local.ports
  name            = "${each.key}_listener"
  protocol        = upper(each.key)
  protocol_port   = each.value
  loadbalancer_id = openstack_lb_loadbalancer_v2.lb_1.id
  default_pool_id = openstack_lb_pool_v2.pool[each.key].id
}

resource "openstack_lb_member_v2" "member" {
  for_each      = local.ports
  name          = "${each.key}_member"
  pool_id       = openstack_lb_pool_v2.pool[each.key].id
  address       = var.lb_member_address
  protocol_port = each.value
}
