provider "scaleway" {
    access_key      = var.access_key
    secret_key      = var.secret_key
    organization_id = var.organization_id
    region          = var.region
}

# Managers

resource "scaleway_instance_server" "manager_init" {
    count = 1
    name  = "manager-${terraform.workspace}-${count.index + 1}"
    type  = "GP1-XS"
    image = "ubuntu-bionic"
    enable_dynamic_ip = "true"

    provisioner "remote-exec" {
        inline = [
            "apt update && apt install -y docker.io",
            "systemctl daemon-reload",
            "systemctl restart docker",
            "docker swarm init --advertise-addr ens2:2377",
            "docker network create --driver=overlay traefik-net",
            "bash -c 'MODE=global docker stack deploy -c <(curl -so - https://raw.githubusercontent.com/ethibox/stacks/v2/traefik-ssl.yml) traefik'",
            "bash -c 'SCHEME=https DOMAIN=portainer.ethibox.net VOLUME_PATH=/mnt/data/portainer/ docker stack deploy -c <(curl -so - https://raw.githubusercontent.com/ethibox/stacks/v2/portainer.yml) portainer'",
            "wget -O /lib/systemd/system/docker-volume.service https://raw.githubusercontent.com/ethibox/stacks/master/docker-volume.service",
            "systemctl enable --now docker-volume",
        ]
    }

    connection {
        type        = "ssh"
        user        = "root"
        host        = self.public_ip
    }
}

resource "scaleway_instance_server" "manager" {
    count = 0
    name  = "manager-${terraform.workspace}-${count.index + 2}"
    type  = "GP1-XS"
    image = "ubuntu-bionic"
    enable_dynamic_ip = "true"

    provisioner "remote-exec" {
        inline = [
            "apt update && apt install -y docker.io",
            "export MANAGER_INIT_PRIVATE_DNS=$(echo ${scaleway_instance_server.manager_init.0.id}.priv.cloud.scaleway.com | cut -d/ -f2)",
            "echo \"${scaleway_instance_server.manager_init.0.private_ip} $MANAGER_INIT_PRIVATE_DNS\" >> /etc/hosts",
            "docker swarm join $MANAGER_INIT_PRIVATE_DNS:2377 --token $(docker -H $MANAGER_INIT_PRIVATE_DNS:2375 swarm join-token -q manager)",
            "sed -i '$ d' /etc/hosts",
            "wget -O /lib/systemd/system/docker-volume.service https://raw.githubusercontent.com/ethibox/stacks/master/docker-volume.service",
            "systemctl enable --now docker-volume",
        ]
    }

    connection {
        type        = "ssh"
        user        = "root"
        host        = self.public_ip
    }
}

# Load balancer

resource "scaleway_lb_ip_beta" "ip" {}

resource "scaleway_lb_beta" "base" {
    ip_id  = scaleway_lb_ip_beta.ip.id
    name   = "load-balancer-${terraform.workspace}"
    region = "fr-par"
    type   = "LB-S"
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
