module "database" {
  source = "../../modules/database"

  database_name               = var.database_name
  comment                     = "created by examples/basic"
  data_retention_time_in_days = 1
}

# Schemas are created inside the first database above. Referencing the module
# output (rather than var.database_name) makes Terraform order the database
# before its schemas without a manual depends_on.
module "schema" {
  source = "../../modules/schema"

  database    = module.database.database_names[0]
  schema_name = var.schema_name
  comment     = "created by examples/basic"
}

# Tags and masking policies land in the first schema of the first database,
# again by module output so the ordering is implicit.
module "governance" {
  source = "../../modules/tag_masking_policies"

  database_name = module.database.database_names[0]
  schema_name   = module.schema.schema_names[0]

  masking_policies = {
    email_mask = {
      data_type      = "VARCHAR"
      unmasked_roles = ["SYSADMIN"]
      masked_value   = "'***MASKED***'"
      comment        = "Masks email addresses from everyone but SYSADMIN"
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

output "database_names" {
  value = module.database.database_names
}

output "schema_names" {
  value = module.schema.fully_qualified_names
}

output "tag_names" {
  value = module.governance.tag_fully_qualified_names
}

output "masking_policy_names" {
  value = module.governance.masking_policy_fully_qualified_names
}
