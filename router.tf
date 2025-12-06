data "openstack_networking_network_v2" "ext_network" {
  name = var.external_network_name
}

resource "openstack_networking_router_v2" "lb_router" {
  name                = "lb_router"
  external_network_id = data.openstack_networking_network_v2.ext_network.id
}

resource "openstack_networking_router_interface_v2" "lb_router_interface" {
  router_id = openstack_networking_router_v2.lb_router.id
  subnet_id = openstack_networking_subnet_v2.lb_subnet.id
}
