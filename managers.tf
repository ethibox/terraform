resource "scaleway_instance_server" "manager_init" {
    count = 1
    name  = "manager-${terraform.workspace}-${count.index + 1}"
    type  = "GP1-XS"
    image = "ubuntu-bionic"
    enable_dynamic_ip = "true"
    security_group_id = scaleway_instance_security_group.default.id

    provisioner "remote-exec" {
        inline = [
            "export DEBIAN_FRONTEND=noninteractive",
            "apt update && apt install -y docker.io python3-pip",
            "docker swarm init --advertise-addr ens2:2377",
            "pip3 install ansible",
            "ansible-pull -U https://github.com/ethibox/ethibox-playbook --connection=local -i localhost, playbook.yml",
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
    count = var.swarm_managers - 1
    name  = "manager-${terraform.workspace}-${count.index + 2}"
    type  = "GP1-XS"
    image = "ubuntu-bionic"
    enable_dynamic_ip = "true"
    security_group_id = scaleway_instance_security_group.default.id

    provisioner "remote-exec" {
        inline = [
            "apt update && apt install -y docker.io",
            "export MANAGER_INIT_PRIVATE_DNS=$(echo ${scaleway_instance_server.manager_init.0.id}.priv.cloud.scaleway.com | cut -d/ -f2)",
            "echo \"${scaleway_instance_server.manager_init.0.private_ip} $MANAGER_INIT_PRIVATE_DNS\" >> /etc/hosts",
            "docker swarm join $MANAGER_INIT_PRIVATE_DNS:2377 --token ${data.external.swarm_tokens.result.manager}",
            "sed -i '$ d' /etc/hosts",
        ]
    }

    connection {
        type        = "ssh"
        user        = "root"
        private_key = file("~/.ssh/id_rsa")
        host        = self.public_ip
    }
}

data "external" "swarm_tokens" {
  program = ["./scripts/fetch-tokens.sh"]

  query = {
    host = scaleway_instance_server.manager_init.0.public_ip
  }

  depends_on = [scaleway_instance_server.manager_init]
}
