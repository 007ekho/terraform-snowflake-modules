output "tag_names" {
  description = "Names of the tags created by this module."
  value       = [for tag in snowflake_tag.tag : tag.name]
}

output "tag_fully_qualified_names" {
  description = "Map from each tag key to its fully qualified Snowflake name."
  value       = { for key, tag in snowflake_tag.tag : key => tag.fully_qualified_name }
}

output "masking_policy_names" {
  description = "Names of the masking policies created by this module."
  value       = [for policy in snowflake_masking_policy.policy : policy.name]
}

output "masking_policy_fully_qualified_names" {
  description = "Map from each masking policy key to its fully qualified Snowflake name."
  value       = { for key, policy in snowflake_masking_policy.policy : key => policy.fully_qualified_name }
}
