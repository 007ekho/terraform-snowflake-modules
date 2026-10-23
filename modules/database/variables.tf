variable "database_name" {
  description = "Names of the databases to create. One database is created per name."
  type        = list(string)

  validation {
    condition     = length(var.database_name) > 0
    error_message = "database_name must contain at least one name."
  }

  validation {
    condition     = alltrue([for name in var.database_name : can(regex("^[A-Za-z_][A-Za-z0-9_$]*$", name))])
    error_message = "Each database name must start with a letter or underscore and may contain only letters, digits, underscores, or dollar signs."
  }
}

variable "comment" {
  description = "Comment attached to each database."
  type        = string
  default     = "my standard database"
}

variable "is_transient" {
  description = "Whether the databases are transient. Transient databases have no Fail-safe period and cannot be cloned into permanent databases."
  type        = bool
  default     = false
}

variable "data_retention_time_in_days" {
  description = "Time Travel retention window, in days. The Standard edition allows 0 or 1; Enterprise and above allow up to 90."
  type        = number
  default     = 10

  validation {
    condition     = var.data_retention_time_in_days >= 0 && var.data_retention_time_in_days <= 90
    error_message = "data_retention_time_in_days must be between 0 and 90."
  }
}
