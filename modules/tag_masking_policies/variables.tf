variable "database_name" {
  description = "Central governance database that holds the tags and masking policies, e.g. GOVERNANCE. The database must already exist."
  type        = string
}

variable "schema_name" {
  description = "Schema that holds the tags and masking policies. The schema must already exist."
  type        = string
  default     = "POLICIES"
}

variable "masking_policies" {
  description = "Masking policies to create. The map key is the policy name."
  type = map(object({
    data_type      = string       # VARCHAR, NUMBER, DATE...
    unmasked_roles = list(string) # roles that see real values
    masked_value   = string       # SQL expression everyone else sees
    comment        = optional(string)
  }))
  default = {}

  validation {
    condition     = alltrue([for policy in values(var.masking_policies) : length(trimspace(policy.masked_value)) > 0])
    error_message = "Each masking policy must set masked_value to a SQL expression, for example \"'***MASKED***'\" or \"NULL\"."
  }
}

variable "tags" {
  description = "Tags to create. The map key is the tag name."
  type = map(object({
    comment                = optional(string)
    ordered_allowed_values = optional(list(string))
    masking_policies       = optional(list(string), []) # keys from var.masking_policies
  }))
  default = {}
}
