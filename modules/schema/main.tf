resource "snowflake_schema" "schema" {
  for_each = toset(var.schema_name)

  database = var.database
  name     = each.value

  comment                     = var.comment
  is_transient                = var.is_transient
  with_managed_access         = var.with_managed_access
  data_retention_time_in_days = var.data_retention_time_in_days
}
