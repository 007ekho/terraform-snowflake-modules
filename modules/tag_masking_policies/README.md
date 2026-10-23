# Snowflake Tags and Masking Policies Module

Creates Snowflake tags and column-level masking policies in a governance
schema, and links each tag to the policies that should apply to columns
carrying it.

This module does not configure the `snowflake` provider. Pass provider
configuration in from the root module that calls it.

The database and schema must already exist. Point this module at a central
governance location rather than at a data schema.

## Usage

```hcl
module "governance" {
  source = "../../modules/tag_masking_policies"

  database_name = "GOVERNANCE"
  schema_name   = "POLICIES"

  masking_policies = {
    email_mask = {
      data_type      = "VARCHAR"
      unmasked_roles = ["DATA_ENGINEER", "SYSADMIN"]
      masked_value   = "'***MASKED***'"
      comment        = "Masks email addresses"
    }
  }

  tags = {
    pii = {
      comment                = "Marks columns holding personally identifiable information"
      ordered_allowed_values = ["email", "phone", "name"]
      masking_policies       = ["email_mask"]
    }
  }
}
```

A tag's `masking_policies` holds **keys from `var.masking_policies`**, not
policy names. The module resolves each key to the created policy's fully
qualified name, so Terraform creates policies before the tags that reference
them without a manual `depends_on`.

Policy and tag names are upper-cased, following Snowflake identifier
convention: the key `email_mask` becomes the policy `EMAIL_MASK`.

## Generated policy body

Each masking policy is generated as:

```sql
CASE
  WHEN IS_ROLE_IN_SESSION('ROLE_A') OR IS_ROLE_IN_SESSION('ROLE_B')
    THEN VAL
  ELSE <masked_value>
END
```

`masked_value` is inserted as raw SQL, so quote string literals yourself:
`"'***MASKED***'"`, not `"***MASKED***"`. Use `"NULL"` to null the column out.

With `unmasked_roles = []` the condition becomes `FALSE`, masking the value
for every role.

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `database_name` | Governance database holding the tags and policies. Must already exist. | `string` | n/a | yes |
| `schema_name` | Schema holding the tags and policies. Must already exist. | `string` | `"POLICIES"` | no |
| `masking_policies` | Masking policies to create, keyed by policy name. | `map(object)` | `{}` | no |
| `tags` | Tags to create, keyed by tag name. | `map(object)` | `{}` | no |

### `masking_policies` object

| Field | Type | Description |
|-------|------|-------------|
| `data_type` | `string` | Return and argument type, e.g. `VARCHAR`, `NUMBER`, `DATE`. |
| `unmasked_roles` | `list(string)` | Roles that see real values. |
| `masked_value` | `string` | SQL expression shown to everyone else. |
| `comment` | `optional(string)` | Policy comment. |

### `tags` object

| Field | Type | Description |
|-------|------|-------------|
| `comment` | `optional(string)` | Tag comment. |
| `ordered_allowed_values` | `optional(list(string))` | Values the tag accepts. Null accepts any value. |
| `masking_policies` | `optional(list(string), [])` | Keys from `var.masking_policies` to attach. |

## Outputs

| Name | Description |
|------|-------------|
| `tag_names` | Names of the tags created by this module. |
| `tag_fully_qualified_names` | Map from each tag key to its fully qualified Snowflake name. |
| `masking_policy_names` | Names of the masking policies created by this module. |
| `masking_policy_fully_qualified_names` | Map from each policy key to its fully qualified Snowflake name. |

## Requirements

| Name | Version |
|------|---------|
| terraform | `>= 1.3` |
| snowflake | `>= 1.0` |

## Privileges

Creating tags and masking policies requires `CREATE TAG` and
`CREATE MASKING POLICY` on the target schema. These are often held by a
dedicated governance role rather than `SYSADMIN`.
