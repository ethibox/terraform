resource "scaleway_instance_server" "worker" {
  count = var.swarm_workers
  name  = "worker-${terraform.workspace}-${count.index + 1}"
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
      "chmod +x /tmp/slave.sh && /tmp/slave.sh $MANAGER_INIT_PRIVATE_DNS ${scaleway_instance_server.manager_init.0.private_ip} ${data.external.swarm_tokens.result.worker}",
    ]
  }

  connection {
    type        = "ssh"
    user        = "root"
    private_key = file("~/.ssh/id_rsa")
    host        = self.public_ip
  }
}
