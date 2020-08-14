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
    forward_protocol = "tcp"
    forward_port = "80"
    server_ips = concat(scaleway_instance_server.manager_init.*.public_ip,scaleway_instance_server.manager.*.public_ip)
}

resource "scaleway_lb_backend_beta" "https" {
    lb_id = scaleway_lb_beta.base.id
    name = "https-443"
    forward_protocol = "tcp"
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

# Jitsi Meet

resource "scaleway_lb_backend_beta" "jitsi" {
    for_each = toset(var.jitsi_ports)

    lb_id = scaleway_lb_beta.base.id
    name = "jitsi-${each.value}"
    forward_protocol = "tcp"
    forward_port = each.value
    server_ips = concat(scaleway_instance_server.manager_init.*.public_ip,scaleway_instance_server.manager.*.public_ip)
}

resource "scaleway_lb_frontend_beta" "jitsi" {
    for_each = toset(var.jitsi_ports)

    lb_id = scaleway_lb_beta.base.id
    backend_id = scaleway_lb_backend_beta.jitsi[each.key].id
    name = "jitsi-${each.value}"
    inbound_port = each.value
}

# Mail

resource "scaleway_lb_backend_beta" "imap" {
    lb_id = scaleway_lb_beta.base.id
    name = "imap-993"
    forward_protocol = "tcp"
    forward_port = "993"
    server_ips = scaleway_instance_server.manager_init.*.public_ip
}

resource "scaleway_lb_frontend_beta" "imap" {
    lb_id = scaleway_lb_beta.base.id
    backend_id = scaleway_lb_backend_beta.imap.id
    name = "imap-993"
    inbound_port = "993"
}

resource "scaleway_lb_backend_beta" "smtp" {
    lb_id = scaleway_lb_beta.base.id
    name = "smtp-587"
    forward_protocol = "tcp"
    forward_port = "587"
    server_ips = scaleway_instance_server.manager_init.*.public_ip
}

resource "scaleway_lb_frontend_beta" "stmp" {
    lb_id = scaleway_lb_beta.base.id
    backend_id = scaleway_lb_backend_beta.smtp.id
    name = "smtp-587"
    inbound_port = "587"
}
