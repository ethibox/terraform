resource "scaleway_instance_security_group" "default" {
  inbound_default_policy = "drop"
  name = "security-group-${terraform.workspace}"

  # SSH

  inbound_rule {
    action = "accept"
    port = 22
  }

  # WEB

  inbound_rule {
    action = "accept"
    port = 80
  }

  inbound_rule {
    action = "accept"
    port = 443
  }

  # MAIL

  inbound_rule {
    action = "accept"
    port = 25
  }

  inbound_rule {
    action = "accept"
    port = 143
  }

  inbound_rule {
    action = "accept"
    port = 587
  }

  inbound_rule {
    action = "accept"
    port = 993
  }

  # DOCKER

  inbound_rule {
    action = "accept"
    port = 4789
    protocol = "UDP"
    ip_range = "10.0.0.0/8"
  }

  inbound_rule {
    action = "accept"
    port = 7946
    ip_range = "10.0.0.0/8"
  }

  inbound_rule {
    action = "accept"
    port = 7946
    protocol = "UDP"
    ip_range = "10.0.0.0/8"
  }

  inbound_rule {
    action = "accept"
    port = 2377
    ip_range = "10.0.0.0/8"
  }

  # GLUSTERFS

  inbound_rule {
    action = "accept"
    port = 24007
    ip_range = "10.0.0.0/8"
  }

  inbound_rule {
    action = "accept"
    port = 24008
    ip_range = "10.0.0.0/8"
  }

  inbound_rule {
    action = "accept"
    port = 49152
    ip_range = "10.0.0.0/8"
  }

  inbound_rule {
    action = "accept"
    port = 2049
    ip_range = "10.0.0.0/8"
  }

  # Jitsi Meet

  inbound_rule {
    action = "accept"
    port = 4443
  }

  inbound_rule {
    action = "accept"
    port = 4444
  }

  inbound_rule {
    action = "accept"
    port = 4445
  }

  inbound_rule {
    action = "accept"
    port = 4446
  }

  inbound_rule {
    action = "accept"
    port = 4447
  }

  inbound_rule {
    action = "accept"
    port = 4448
  }

  inbound_rule {
    action = "accept"
    port = 4449
  }

  # Gogs

  inbound_rule {
    action = "accept"
    port = 10022
  }
}
