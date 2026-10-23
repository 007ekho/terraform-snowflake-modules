resource "snowflake_database" "database" {
  for_each = toset(var.database_name)

  name                        = each.value
  comment                     = var.comment
  is_transient                = var.is_transient
  data_retention_time_in_days = var.data_retention_time_in_days
}
