resource "snowflake_tag" "tag" {
  for_each = var.tags

  name     = upper(each.key)
  database = var.database_name
  schema   = var.schema_name

  comment = each.value.comment

  # allowed_values is deprecated in the provider; ordered_allowed_values is
  # the supported field. Null leaves the tag accepting any value.
  ordered_allowed_values = each.value.ordered_allowed_values

  # Each entry in a tag's masking_policies is a key from var.masking_policies.
  # Resolving it through the resource (rather than building the name by hand)
  # makes Terraform create the policy before the tag that references it.
  masking_policies = [
    for policy_key in each.value.masking_policies :
    snowflake_masking_policy.policy[policy_key].fully_qualified_name
  ]
}
