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

## Using these modules in another project

These modules are consumed straight from Git. There is no registry to publish
to and nothing to install.

### Module source syntax

```hcl
module "database" {
  source = "git::https://github.com/007ekho/terraform-snowflake-modules.git//modules/database?ref=v0.1.0"

  database_name = ["analytics"]
}
```

Three parts of that URL matter:

| Part | Why |
|------|-----|
| `git::` | Tells Terraform to clone the repository instead of looking the address up in the public registry. |
| `//modules/database` | The **double** slash separates the repository from the subdirectory inside it. A single slash makes Terraform try to clone a repository that does not exist. |
| `?ref=v0.1.0` | Pins a tag, branch, or commit SHA. Leave it out and you silently track `main`, so any change here alters the next `apply` in every project that consumes it. Always pin. |

Run `terraform init` after adding or changing a module source. Terraform caches
the clone under `.terraform/modules`, and changing `ref` requires
`terraform init -upgrade` to pick up the new revision.

### Authentication

This repository is private, so Terraform needs Git credentials to clone it.

**Locally**, if you use the GitHub CLI, you already have them: `gh auth login`
configures Git's credential helper and `terraform init` authenticates over
HTTPS with no further setup.

**Over SSH** instead, use:

```hcl
source = "git::ssh://git@github.com/007ekho/terraform-snowflake-modules.git//modules/database?ref=v0.1.0"
```

**In CI**, runners have no credential helper. Use either a read-only deploy key
scoped to this repository, or a personal access token with `repo` scope,
rewriting the URL so Git supplies it:

```sh
git config --global url."https://x-access-token:${GITHUB_TOKEN}@github.com/".insteadOf "https://github.com/"
```

### A complete root configuration

A project consuming all three modules needs its own `terraform` block,
provider configuration, and credentials. The modules supply none of these.

```hcl
terraform {
  required_version = ">= 1.3"

  required_providers {
    snowflake = {
      source  = "snowflakedb/snowflake"
      version = ">= 1.0"
    }
  }
}

provider "snowflake" {
  organization_name = var.snowflake_org
  account_name      = var.snowflake_account
  user              = var.snowflake_user
  role              = "SYSADMIN"
  authenticator     = "SNOWFLAKE_JWT"
  private_key       = var.snowflake_private_key
}

module "database" {
  source = "git::https://github.com/007ekho/terraform-snowflake-modules.git//modules/database?ref=v0.1.0"

  database_name               = ["analytics"]
  comment                     = "Analytics platform"
  data_retention_time_in_days = 1
}

module "schema" {
  source = "git::https://github.com/007ekho/terraform-snowflake-modules.git//modules/schema?ref=v0.1.0"

  database    = module.database.database_names[0]
  schema_name = ["raw", "staging", "marts"]
}

module "governance" {
  source = "git::https://github.com/007ekho/terraform-snowflake-modules.git//modules/tag_masking_policies?ref=v0.1.0"

  database_name = module.database.database_names[0]
  schema_name   = module.schema.schema_names[0]

  masking_policies = {
    email_mask = {
      data_type      = "VARCHAR"
      unmasked_roles = ["SYSADMIN"]
      masked_value   = "'***MASKED***'"
    }
  }

  tags = {
    pii = {
      comment          = "Marks columns holding personally identifiable information"
      masking_policies = ["email_mask"]
    }
  }
}
```

Two things that example relies on:

**Pass module outputs, not repeated literals.** `module.schema` takes
`module.database.database_names[0]` rather than `"analytics"` again. That
reference is what makes Terraform create the database before the schemas
inside it, with no `depends_on`.

**`source` must be a literal string.** Terraform resolves module sources
before evaluating anything else, so variables, locals, and interpolation are
all rejected there with `Variables may not be used here`. That means the URL
and the `ref` are repeated verbatim in every block, and bumping a version is
a find-and-replace across them. Tools such as `tfupdate` automate it; so does
Terragrunt, if you already use it.

### Versioning

Consumers pin a tag, so cut one whenever you change a module:

```sh
git tag v0.1.0
git push origin v0.1.0
```

Treat renamed or removed variables, and renamed resources, as breaking: a
renamed resource makes Terraform destroy and recreate the object unless the
module ships a `moved` block.

## Example in this repository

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
