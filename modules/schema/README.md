# Snowflake Schema Module

Creates one or more schemas inside an existing Snowflake database, with a
consistent comment, transience setting, managed-access setting, and Time
Travel retention window.

This module does not configure the `snowflake` provider. Pass provider
configuration in from the root module that calls it.

## Usage

```hcl
module "schema" {
  source = "../../modules/schema"

  database    = "analytics"
  schema_name = ["raw", "staging", "marts"]
}
```

Pair it with the database module so Terraform orders them correctly. Reference
the database module's output rather than repeating the name as a literal, and
the dependency is implicit:

```hcl
module "database" {
  source        = "../../modules/database"
  database_name = ["analytics"]
}

module "schema" {
  source      = "../../modules/schema"
  database    = module.database.database_names[0]
  schema_name = ["raw", "staging"]
}
```

One schema is created per entry in `schema_name`, keyed by name via `for_each`.
Adding or removing a name affects only that schema.

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `database` | Name of the database that will hold these schemas. Must already exist. | `string` | n/a | yes |
| `schema_name` | Names of the schemas to create. One schema per name. | `list(string)` | n/a | yes |
| `comment` | Comment attached to each schema. | `string` | `"my standard schema"` | no |
| `is_transient` | Whether the schemas are transient. | `bool` | `false` | no |
| `with_managed_access` | Whether the schemas use managed access, where only the schema owner may grant privileges on contained objects. | `bool` | `false` | no |
| `data_retention_time_in_days` | Time Travel retention window, in days. Null inherits from the parent database. | `number` | `null` | no |

### Notes on inputs

`data_retention_time_in_days` defaults to `null` so schemas inherit whatever
the parent database is set to, which is usually what you want. Set it only to
deliberately diverge from the database.

`is_transient` is a no-op inside a transient database: schemas there are always
transient. It also cannot be changed after creation, so switching it forces the
schema to be replaced.

## Outputs

| Name | Description |
|------|-------------|
| `schema_names` | Names of the schemas created by this module. |
| `schema_ids` | Map from each requested schema name to its Terraform resource ID. |
| `fully_qualified_names` | Map from each requested schema name to its fully qualified Snowflake name. |

## Requirements

| Name | Version |
|------|---------|
| terraform | `>= 1.3` |
| snowflake | `>= 1.0` |
