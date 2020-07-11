resource "scaleway_instance_security_group" "default" {
  inbound_default_policy = "drop"
  name = "Security group"

  inbound_rule {
    action = "accept"
    port = 22
  }

  inbound_rule {
    action = "accept"
    port = 80
  }

  inbound_rule {
    action = "accept"
    port = 443
  }
}
