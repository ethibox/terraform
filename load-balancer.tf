resource "scaleway_lb_ip_beta" "ip" {}

resource "scaleway_lb_beta" "base" {
    ip_id  = scaleway_lb_ip_beta.ip.id
    name   = "load-balancer-${terraform.workspace}"
    region = "fr-par"
    type   = "lb-s"
}

resource "scaleway_lb_backend_beta" "http" {
    lb_id = scaleway_lb_beta.base.id
    name = "http-80"
    forward_protocol = "http"
    forward_port = "80"
    server_ips = concat(scaleway_instance_server.manager_init.*.public_ip,scaleway_instance_server.manager.*.public_ip)
}

resource "scaleway_lb_backend_beta" "https" {
    lb_id = scaleway_lb_beta.base.id
    name = "https-443"
    forward_protocol = "http"
    forward_port = "443"
    server_ips = concat(scaleway_instance_server.manager_init.*.public_ip,scaleway_instance_server.manager.*.public_ip)
}

resource "scaleway_lb_frontend_beta" "http" {
    lb_id = scaleway_lb_beta.base.id
    backend_id = scaleway_lb_backend_beta.http.id
    name = "http-80"
    inbound_port = "80"
}

resource "scaleway_lb_frontend_beta" "https" {
    lb_id = scaleway_lb_beta.base.id
    backend_id = scaleway_lb_backend_beta.https.id
    name = "https-443"
    inbound_port = "443"
}
