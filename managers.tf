resource "scaleway_instance_volume" "manager_init_volume" {
  count      = 1
  type       = "b_ssd"
  name       = "manager-init-volume-${count.index + 1}"
  size_in_gb = 300
}

resource "scaleway_instance_ip" "manager_init_ip" {}

resource "scaleway_instance_server" "manager_init" {
  count = 1
  name  = "manager-${terraform.workspace}-${count.index + 1}"
  type  = "GP1-XS"
  image = "ubuntu-bionic"
  ip_id = scaleway_instance_ip.manager_init_ip.id
  security_group_id = scaleway_instance_security_group.default.id

  root_volume {
    size_in_gb = 150
  }

  provisioner "file" {
    source      = "scripts/master.sh"
    destination = "/tmp/master.sh"
  }

  provisioner "remote-exec" {
    inline = [
      "export MANAGER_INIT_PRIVATE_DNS=$(echo ${scaleway_instance_server.manager_init.0.id}.priv.instances.scw.cloud | cut -d/ -f2)",
      "chmod +x /tmp/master.sh && /tmp/master.sh $MANAGER_INIT_PRIVATE_DNS",
    ]
  }

  connection {
    type        = "ssh"
    user        = "root"
    private_key = file("~/.ssh/id_rsa")
    host        = self.public_ip
  }

  additional_volume_ids = concat(scaleway_instance_volume.manager_init_volume.*.id)
}

resource "scaleway_instance_server" "manager" {
  count = var.managers - 1
  name  = "manager-${terraform.workspace}-${count.index + 2}"
  type  = "GP1-XS"
  image = "ubuntu-bionic"
  enable_dynamic_ip = "true"
  security_group_id = scaleway_instance_security_group.default.id

  provisioner "file" {
    source      = "scripts/slave.sh"
    destination = "/tmp/slave.sh"
  }

  provisioner "remote-exec" {
    inline = [
      "export MANAGER_INIT_PRIVATE_DNS=$(echo ${scaleway_instance_server.manager_init.0.id}.priv.instances.scw.cloud | cut -d/ -f2)",
      "chmod +x /tmp/slave.sh && /tmp/slave.sh $MANAGER_INIT_PRIVATE_DNS ${scaleway_instance_server.manager_init.0.private_ip} ${data.external.swarm_tokens.result.manager}",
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
