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
        private_key = file("~/.ssh/id_rsa")
        host        = self.public_ip
    }
}

resource "scaleway_instance_server" "manager" {
    count = var.swarm_managers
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
        private_key = file("~/.ssh/id_rsa")
        host        = self.public_ip
    }
}
