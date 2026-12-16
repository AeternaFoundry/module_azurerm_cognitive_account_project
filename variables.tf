variable "cognitive_account_projects" {
  description = <<EOT
Map of cognitive_account_projects, attributes below
Required:
    - cognitive_account_id
    - location
    - name
    - identity (block):
        - identity_ids (optional)
        - type (required)
Optional:
    - description
    - display_name
    - tags
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    cognitive_account_id = string
    location             = string
    name                 = string
    description          = optional(string)
    display_name         = optional(string)
    tags                 = optional(map(string))
    identity = object({
      identity_ids = optional(set(string))
      type         = string
    })
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.cognitive_account_projects : (
        can(regex("^[a-zA-Z0-9][a-zA-Z0-9_.-]{1,63}$", v.name))
      )
    ])
    error_message = "The Cognitive Services Account Project Name must be between 2 and 64 characters long, start with an alphanumeric character, and contain only alphanumeric characters, dashes(-), periods(.) or underscores(_)."
  }
  validation {
    condition = alltrue([
      for k, v in var.cognitive_account_projects : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.cognitive_account_projects : (
        contains(["UserAssigned", "SystemAssigned", "SystemAssigned, UserAssigned"], v.identity.type)
      )
    ])
    error_message = "must be one of: \"UserAssigned\", \"SystemAssigned\", \"SystemAssigned, UserAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.cognitive_account_projects : (
        v.identity.identity_ids == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))]))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.cognitive_account_projects : (
        v.description == null || (length(v.description) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.cognitive_account_projects : (
        v.display_name == null || (length(v.display_name) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.cognitive_account_projects : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 5 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

