output "database_names" {
  description = "Names of the databases created by this module."
  value       = [for db in snowflake_database.database : db.name]
}

output "database_ids" {
  description = "Map from each requested database name to its Terraform resource ID."
  value       = { for name, db in snowflake_database.database : name => db.id }
}
