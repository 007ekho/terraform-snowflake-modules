variable "database_name" {
  description = "Names of the databases to create."
  type        = list(string)
}

variable "schema_name" {
  description = "Names of the schemas to create inside the first database."
  type        = list(string)
}

variable "vault_address" {
  description = "Vault server address. Leave null to use the VAULT_ADDR environment variable."
  type        = string
  default     = null
}

variable "vault_kv_mount" {
  description = "Mount path of the Vault KV v2 secrets engine."
  type        = string
  default     = "secret"
}

variable "vault_secret_path" {
  description = "Path of the secret within the KV mount holding the Snowflake credentials."
  type        = string
  default     = "datheon/snowflake_data"
}

variable "tag_name" {
  description = "Names of the tags to create."
  type        = list(string)
}
