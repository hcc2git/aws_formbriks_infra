variable "owner_prefix" {
  description = "Your initials"
  type        = string
  default     = "hc"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "lab"
}

locals {
  name_prefix = "${var.owner_prefix}-formbricks"
}
