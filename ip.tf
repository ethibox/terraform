resource "openstack_networking_floatingip_v2" "fip_1" {
  pool = var.external_network_name
}

resource "openstack_networking_floatingip_associate_v2" "fip_1" {
  floating_ip = openstack_networking_floatingip_v2.fip_1.address
  port_id     = openstack_lb_loadbalancer_v2.lb_1.vip_port_id
}

output "loadbalancer_floating_ip" {
  description = "The floating IP address of the load balancer"
  value       = openstack_networking_floatingip_v2.fip_1.address
}
