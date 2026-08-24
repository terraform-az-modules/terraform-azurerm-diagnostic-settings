##-----------------------------------------------------------------------------
## Variables
##-----------------------------------------------------------------------------
variable "location" {
  description = "Azure region for the complete example."
  type        = string
  default     = "centralindia"
}

variable "environment" {
  description = "Environment name."
  type        = string
  default     = "test"
}

variable "extra_tags" {
  description = "Additional tags for the example resources."
  type        = map(string)
  default = {
    Owner = "platform"
  }
}

variable "private_dns_zone_ids" {
  type        = string
  default     = null
  description = "The ID of the private DNS zone."
}