# Terraform

## Quick start

Download your `clouds.yaml` file to the `~/.config/openstack/` directory.

Each OpenStack provider has its own Terraform workspace, named after its cloud in `clouds.yaml`. The workspace selects the cloud and keeps a separate state, so `OS_CLOUD` is not used.

Initialize and create a workspace for each cloud (once):

```bash
terraform init
terraform workspace new <openstack|infomaniak|ovh>
```

Select a workspace, then plan & apply the infrastructure:

```bash
terraform workspace select <openstack|infomaniak|ovh>
terraform plan
terraform apply
```

Examples:

```bash
terraform workspace select ovh
TF_VAR_lb_member_address=<IP> TF_VAR_external_network_name=Ext-Net terraform plan

terraform workspace select infomaniak
TF_VAR_lb_member_address=<IP> TF_VAR_external_network_name=ext-floating1 terraform plan
```
