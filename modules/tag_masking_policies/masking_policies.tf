resource "snowflake_masking_policy" "policy" {
  for_each = var.masking_policies

  name             = upper(each.key)
  database         = var.database_name
  schema           = var.schema_name
  return_data_type = each.value.data_type
  comment          = each.value.comment

  argument {
    name = "VAL"
    type = each.value.data_type
  }

  # With no unmasked_roles the WHEN clause would be empty and the SQL invalid,
  # so fall back to FALSE, which masks the value for everyone.
  body = <<-SQL
    CASE
      WHEN ${length(each.value.unmasked_roles) > 0 ? join(" OR ", [for role in each.value.unmasked_roles : "IS_ROLE_IN_SESSION('${upper(role)}')"]) : "FALSE"}
        THEN VAL
      ELSE ${each.value.masked_value}
    END
  SQL
}
