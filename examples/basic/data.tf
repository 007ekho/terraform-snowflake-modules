# Reads the Snowflake credentials from Vault's KV v2 engine.
#
# This is an ephemeral resource, not a data source: the values are fetched
# fresh on every operation and are never persisted to Terraform state or
# to the plan file. That matters here because private_key is a secret.
#
# Expects the secret at secret/datheon/snowflake_data, holding these keys:
#   org_name, account_name, user, role, warehouse, private_key
ephemeral "vault_kv_secret_v2" "snowflake" {
  mount = var.vault_kv_mount
  name  = var.vault_secret_path
}
