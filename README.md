# Terraform

[![License](https://img.shields.io/badge/license-GPL%20v3%2B-yellow.svg?label=License&style=flat&colorA=2B323B&colorB=1e2329)](LICENSE.txt)

Terraform configuration to deploy on OpenStack providers (Infomaniak, OVH, ...)

## 📦 Installation

Download your `clouds.yaml` file to the `~/.config/openstack/` directory.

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

## 🫱 Contributing

We welcome contributions in all forms. Feel free to open an [issue](https://github.com/ethibox/terraform/issues) or a [pull request](https://github.com/ethibox/terraform/pulls).

To report a vulnerability, please read the [security policy](SECURITY.md).

## 🎁 Support me

Please support me with a one-time or a monthly donation and help me continue my activities.

[![Github sponsor](https://img.shields.io/badge/sponsor-30363D?style=for-the-badge&logo=GitHub-Sponsors)](https://github.com/sponsors/johackim/)

## 📜 License

This project is licensed under the GNU GPL v3.0 - see the [LICENSE.txt](LICENSE.txt) file for details

**Free Software, Hell Yeah!**
