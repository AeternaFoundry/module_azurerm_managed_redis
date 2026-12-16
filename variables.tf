variable "managed_redis" {
  description = <<EOT
Map of managed_redis, attributes below
Required:
    - location
    - name
    - resource_group_name
    - sku_name
Optional:
    - high_availability_enabled
    - public_network_access
    - tags
    - customer_managed_key (block):
        - key_vault_key_id (required)
        - user_assigned_identity_id (required)
    - default_database (block):
        - access_keys_authentication_enabled (optional)
        - client_protocol (optional)
        - clustering_policy (optional)
        - eviction_policy (optional)
        - geo_replication_group_name (optional)
        - module (optional, block):
            - args (optional)
            - name (required)
        - persistence_append_only_file_backup_frequency (optional)
        - persistence_redis_database_backup_frequency (optional)
    - identity (block):
        - identity_ids (optional)
        - type (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location                  = string
    name                      = string
    resource_group_name       = string
    sku_name                  = string
    high_availability_enabled = optional(bool)
    public_network_access     = optional(string)
    tags                      = optional(map(string))
    customer_managed_key = optional(object({
      key_vault_key_id          = string
      user_assigned_identity_id = string
    }))
    default_database = optional(object({
      access_keys_authentication_enabled = optional(bool)
      client_protocol                    = optional(string)
      clustering_policy                  = optional(string)
      eviction_policy                    = optional(string)
      geo_replication_group_name         = optional(string)
      module = optional(list(object({
        args = optional(string)
        name = string
      })))
      persistence_append_only_file_backup_frequency = optional(string)
      persistence_redis_database_backup_frequency   = optional(string)
    }))
    identity = optional(object({
      identity_ids = optional(set(string))
      type         = string
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.managed_redis : (
        v.default_database == null || (v.default_database.module == null || (length(v.default_database.module) <= 4))
      )
    ])
    error_message = "Each module list must contain at most 4 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_redis : (
        (length(v.name) >= 3 && length(v.name) <= 63) && (!can(regex("--", v.name))) && (can(regex("^[A-Za-z0-9][A-Za-z0-9-]+[A-Za-z0-9]$", v.name)))
      )
    ])
    error_message = "all of: must be between 3 and 63 characters; must not contain any consecutive hyphens; can only contain letters, numbers and hyphens. The first and last characters must each be a letter or a number"
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_redis : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_redis : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_redis : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_redis : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_redis : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_redis : (
        v.customer_managed_key == null || (can(regex("^(/[^/]+/[^/]+)+$", v.customer_managed_key.user_assigned_identity_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_redis : (
        v.default_database == null || (v.default_database.client_protocol == null || (contains(["Encrypted", "Plaintext"], v.default_database.client_protocol)))
      )
    ])
    error_message = "must be one of: \"Encrypted\", \"Plaintext\""
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_redis : (
        v.default_database == null || (v.default_database.clustering_policy == null || (contains(["EnterpriseCluster", "NoCluster", "OSSCluster"], v.default_database.clustering_policy)))
      )
    ])
    error_message = "must be one of: \"EnterpriseCluster\", \"NoCluster\", \"OSSCluster\""
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_redis : (
        v.default_database == null || (v.default_database.eviction_policy == null || (contains(["AllKeysLFU", "AllKeysLRU", "AllKeysRandom", "NoEviction", "VolatileLFU", "VolatileLRU", "VolatileRandom", "VolatileTTL"], v.default_database.eviction_policy)))
      )
    ])
    error_message = "must be one of: \"AllKeysLFU\", \"AllKeysLRU\", \"AllKeysRandom\", \"NoEviction\", \"VolatileLFU\", \"VolatileLRU\", \"VolatileRandom\", \"VolatileTTL\""
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_redis : (
        v.default_database == null || (v.default_database.geo_replication_group_name == null || ((length(v.default_database.geo_replication_group_name) >= 1 && length(v.default_database.geo_replication_group_name) <= 63) && (can(regex("^[a-zA-Z0-9-]+$", v.default_database.geo_replication_group_name))) && (can(regex("^[a-zA-Z0-9]", v.default_database.geo_replication_group_name))) && (can(regex("[a-zA-Z0-9]$", v.default_database.geo_replication_group_name))) && (!can(regex("--", v.default_database.geo_replication_group_name)))))
      )
    ])
    error_message = "all of: must be between 1 and 63 characters; can only contain letters, numbers, and hyphens; must start with a letter or number; must end with a letter or number; cannot contain consecutive hyphens"
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_redis : (
        v.default_database == null || (v.default_database.module == null || alltrue([for item in v.default_database.module : (contains(["RedisBloom", "RedisTimeSeries", "RediSearch", "RedisJSON"], item.name))]))
      )
    ])
    error_message = "must be one of: \"RedisBloom\", \"RedisTimeSeries\", \"RediSearch\", \"RedisJSON\""
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_redis : (
        v.default_database == null || (v.default_database.persistence_redis_database_backup_frequency == null || (contains(["12h", "1h", "6h"], v.default_database.persistence_redis_database_backup_frequency)))
      )
    ])
    error_message = "must be one of: \"12h\", \"1h\", \"6h\""
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_redis : (
        v.identity == null || (contains(["UserAssigned", "SystemAssigned", "SystemAssigned, UserAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: \"UserAssigned\", \"SystemAssigned\", \"SystemAssigned, UserAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_redis : (
        v.identity == null || (v.identity.identity_ids == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))])))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_redis : (
        v.public_network_access == null || (contains(["Disabled", "Enabled"], v.public_network_access))
      )
    ])
    error_message = "must be one of: \"Disabled\", \"Enabled\""
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_redis : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 7 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

