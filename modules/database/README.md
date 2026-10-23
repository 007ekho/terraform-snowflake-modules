# Snowflake Database Module

Creates one or more Snowflake databases with a consistent comment, transience
setting, and Time Travel retention window.

This module does not configure the `snowflake` provider. Pass provider
configuration in from the root module that calls it.

## Usage

```hcl
module "database" {
  source = "../../modules/database"

  database_name = ["analytics_raw", "analytics_staging"]
}
```

Overriding the defaults:

```hcl
module "database" {
  source = "../../modules/database"

  database_name               = ["scratch"]
  comment                     = "ephemeral scratch space"
  is_transient                = true
  data_retention_time_in_days = 0
}
```

One database is created per entry in `database_name`, keyed by name via
`for_each`. Adding or removing a name affects only that database; the others
are untouched.

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `database_name` | Names of the databases to create. One database per name. | `list(string)` | n/a | yes |
| `comment` | Comment attached to each database. | `string` | `"my standard database"` | no |
| `is_transient` | Whether the databases are transient. Transient databases have no Fail-safe period and cannot be cloned into permanent databases. | `bool` | `false` | no |
| `data_retention_time_in_days` | Time Travel retention window, in days. | `number` | `10` | no |

### Input validation

`database_name` must contain at least one entry, and each name must start with
a letter or underscore and contain only letters, digits, underscores, or dollar
signs.

`data_retention_time_in_days` must be between 0 and 90. Note that the limit
depends on your Snowflake edition: Standard allows only 0 or 1, while
Enterprise and above allow up to 90. The default of `10` therefore requires
Enterprise or higher.

## Outputs

| Name | Description |
|------|-------------|
| `database_names` | Names of the databases created by this module. |
| `database_ids` | Map from each requested database name to its Terraform resource ID. |

## Requirements

| Name | Version |
|------|---------|
| terraform | `>= 1.3` |
| snowflake | `>= 1.0` |

## Development

The module is validated without Snowflake credentials:

```sh
terraform fmt -recursive -check
terraform -chdir=examples/basic init -backend=false
terraform -chdir=examples/basic validate
```

Running `plan` or `apply` from `examples/basic` does require credentials. The
provider reads `SNOWFLAKE_ACCOUNT`, `SNOWFLAKE_USER`, `SNOWFLAKE_ROLE`, and an
authentication secret from the environment.
