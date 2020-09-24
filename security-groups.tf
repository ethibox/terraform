resource "scaleway_instance_security_group" "default" {
	name = "security-group-${terraform.workspace}"
	inbound_default_policy = "drop"
	outbound_default_policy = "accept"
	stateful = true

	inbound_rule {
		action = "accept"
		port = 4789
		protocol = "UDP"
		ip_range = "10.0.0.0/8"
	}

	inbound_rule {
		action = "accept"
		port_range = "10000-18191"
		protocol = "UDP"
	}

	inbound_rule {
		action = "accept"
		port = 7946
		protocol = "UDP"
		ip_range = "10.0.0.0/8"
	}

	dynamic "inbound_rule" {
		for_each = toset(var.internal_ports)

		content {
			action   = "accept"
			port     = inbound_rule.value
			protocol = "TCP"
			ip_range = "10.0.0.0/8"
		}
	}

	dynamic "inbound_rule" {
		for_each = toset(var.external_ports)

		content {
			action   = "accept"
			port     = inbound_rule.value
			protocol = "TCP"
		}
	}

	dynamic "inbound_rule" {
		for_each = toset(var.other_ports)

		content {
			action   = "accept"
			port     = inbound_rule.value
			protocol = "TCP"
		}
	}
}
