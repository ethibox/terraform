output "swarm_manager_token" {
  value = "${data.external.swarm_tokens.result.manager}"
}

output "swarm_worker_token" {
  value = "${data.external.swarm_tokens.result.worker}"
}

output "workspace" {
  value = "${terraform.workspace}"
}
