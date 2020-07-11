resource "scaleway_instance_security_group" "default" {
  inbound_default_policy = "drop"
  name = "Security group"

  # SSH

  inbound_rule {
    action = "accept"
    port = 22
  }

  inbound_rule {
    action = "accept"
    port = 80
  }

  # WEB

  inbound_rule {
    action = "accept"
    port = 443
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
}
