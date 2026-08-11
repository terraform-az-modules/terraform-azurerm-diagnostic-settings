##-----------------------------------------------------------------------------
## Variables
##-----------------------------------------------------------------------------
variable "name" {
  description = "Name of the Azure Monitor Diagnostic Setting."
  type        = string

  validation {
    condition     = length(trimspace(var.name)) > 0
    error_message = "The diagnostic setting name must not be empty."
  }
}

variable "target_resource_id" {
  description = "Azure Resource ID to which the diagnostic setting is applied."
  type        = string

  validation {
    condition     = length(trimspace(var.target_resource_id)) > 0
    error_message = "target_resource_id must not be empty."
  }
}

variable "log_analytics_workspace_id" {
  description = "ID of the Log Analytics Workspace receiving diagnostics."
  type        = string
  default     = null
}

variable "storage_account_id" {
  description = "ID of the Storage Account receiving diagnostics."
  type        = string
  default     = null
}

variable "eventhub_authorization_rule_id" {
  description = "Event Hub Authorization Rule ID receiving diagnostics."
  type        = string
  default     = null
}

variable "eventhub_name" {
  description = "Event Hub name receiving diagnostics."
  type        = string
  default     = null
}

variable "partner_solution_id" {
  description = "Partner Solution resource ID receiving diagnostics."
  type        = string
  default     = null
}

variable "log_analytics_destination_type" {
  description = "Log Analytics destination type. Valid values are AzureDiagnostics or Dedicated."
  type        = string
  default     = "Dedicated"

  validation {
    condition     = contains(["AzureDiagnostics", "Dedicated"], var.log_analytics_destination_type)
    error_message = "log_analytics_destination_type must be AzureDiagnostics or Dedicated."
  }
}

variable "logs" {
  description = <<-EOT
    Diagnostic log blocks. Each object must specify exactly one of category
    or category_group.
  EOT

  type = list(object({
    category       = optional(string)
    category_group = optional(string)
  }))

  default = []

  validation {
    condition = alltrue([
      for log in var.logs :
      (try(log.category, null) != null) != (try(log.category_group, null) != null)
    ])
    error_message = "Each log must specify exactly one of category or category_group."
  }
}

variable "metrics" {
  description = "Diagnostic metric categories to enable."
  type = list(object({
    category = string
  }))

  default = []

  validation {
    condition = alltrue([
      for metric in var.metrics : length(trimspace(metric.category)) > 0
    ])
    error_message = "Every metric category must be a non-empty string."
  }
}

variable "timeouts" {
  description = "Timeouts for diagnostic setting operations."
  type = object({
    create = optional(string, "30m")
    read   = optional(string, "5m")
    update = optional(string, "30m")
    delete = optional(string, "1h")
  })

  default = {}
}

variable "extra_tags" {
  description = "Additional tags retained for module consistency. Diagnostic settings themselves do not expose a tags argument in AzureRM."
  type        = map(string)
  default     = {}
}
