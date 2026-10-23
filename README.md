# Snowflake Terraform Modules

Reusable Terraform modules for provisioning Snowflake objects.

## Modules

| Module | Purpose |
|--------|---------|
| [`modules/database`](modules/database) | Creates one or more databases. |
| [`modules/schema`](modules/schema) | Creates one or more schemas inside an existing database. |
| [`modules/tag_masking_policies`](modules/tag_masking_policies) | Creates tags and column-level masking policies, and links them. |

Each module has its own README with inputs, outputs, and usage.

## Design

None of the modules configure the `snowflake` provider. Provider
configuration, credentials, and state belong to the root configuration that
calls them, which keeps each module reusable across accounts and
environments.

Every module creates its objects with `for_each` over a map or list, keyed by
name, so adding or removing one entry leaves the others untouched.

## Example

[`examples/basic`](examples/basic) is a working root configuration that calls
all three modules. It sources Snowflake credentials from HashiCorp Vault using
an `ephemeral` resource, so the private key is never written to Terraform state
or to a plan file.

```sh
cd examples/basic
export VAULT_ADDR=https://your-vault:8200
terraform init
terraform plan -var-file=dev.tfvars
```

## Local development

The modules can be validated without Snowflake or Vault credentials:

```sh
terraform fmt -recursive -check
terraform -chdir=examples/basic init -backend=false
terraform -chdir=examples/basic validate
```

`plan` and `apply` need real credentials; `validate` does not.

## Requirements

| Name | Version |
|------|---------|
| terraform | `>= 1.10` (examples, for `ephemeral`) |
| terraform | `>= 1.3` (modules) |
| snowflake | `>= 1.0` |
| vault | `>= 4.0` (examples only) |
