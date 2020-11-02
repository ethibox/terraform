variable "managers" {
  default = 1
}

variable "workers" {
  default = 0
}

variable "region" {
  default = "fr-par"
}

variable "external_ports" {
  default = ["22", "80", "443", "25", "143", "587", "993"]
}

variable "internal_ports" {
  default = ["4789", "7946", "2377", "24007", "24008", "49152", "2049"]
}

variable "other_ports" {
  default = ["10022", "4443", "4444", "4445" , "4446", "4447", "4448", "4449", "4450", "4451", "4452", "4453", "4454"]
}
