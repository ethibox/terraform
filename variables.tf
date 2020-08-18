variable "managers" {
  default = 1
}

variable "workers" {
  default = 0
}

variable "region" {
  default = "fr-par"
}

variable "access_key" {
  default = ""
}

variable "secret_key" {
  default = ""
}

variable "organization_id" {
  default = ""
}

variable "jitsi_ports" {
  default = ["4443", "4444", "4445", "4446", "4447", "4448", "4449"]
}
