variable "database" {
  description = "Name of the database that will hold these schemas. The database must already exist."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z_][A-Za-z0-9_$]*$", var.database))
    error_message = "database must start with a letter or underscore and may contain only letters, digits, underscores, or dollar signs."
  }
}

variable "schema_name" {
  description = "Names of the schemas to create. One schema is created per name."
  type        = list(string)

  validation {
    condition     = length(var.schema_name) > 0
    error_message = "schema_name must contain at least one name."
  }

  validation {
    condition     = alltrue([for name in var.schema_name : can(regex("^[A-Za-z_][A-Za-z0-9_$]*$", name))])
    error_message = "Each schema name must start with a letter or underscore and may contain only letters, digits, underscores, or dollar signs."
  }
}

variable "comment" {
  description = "Comment attached to each schema."
  type        = string
  default     = "my standard schema"
}

variable "is_transient" {
  description = "Whether the schemas are transient. Transient schemas have no Fail-safe period. Note that a schema inside a transient database is always transient."
  type        = bool
  default     = false
}

variable "with_managed_access" {
  description = "Whether the schemas use managed access, where only the schema owner may grant privileges on objects within them."
  type        = bool
  default     = false
}

variable "data_retention_time_in_days" {
  description = "Time Travel retention window, in days. Leave null to inherit the setting from the parent database."
  type        = number
  default     = null

  validation {
    condition     = var.data_retention_time_in_days == null || (var.data_retention_time_in_days >= 0 && var.data_retention_time_in_days <= 90)
    error_message = "data_retention_time_in_days must be null, or between 0 and 90."
  }
}
