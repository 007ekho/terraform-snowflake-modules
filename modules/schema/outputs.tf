output "schema_names" {
  description = "Names of the schemas created by this module."
  value       = [for schema in snowflake_schema.schema : schema.name]
}

output "schema_ids" {
  description = "Map from each requested schema name to its Terraform resource ID."
  value       = { for name, schema in snowflake_schema.schema : name => schema.id }
}

output "fully_qualified_names" {
  description = "Map from each requested schema name to its fully qualified Snowflake name."
  value       = { for name, schema in snowflake_schema.schema : name => schema.fully_qualified_name }
}
