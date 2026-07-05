variable "subscription_id" {
  type        = string
  description = "Target Azure subscription ID."
}

variable "tenant_id" {
  type        = string
  description = "Microsoft Entra tenant ID."
}

variable "location" {
  type        = string
  description = "Azure region for lab resources."
  default     = "eastus"
}

variable "prefix" {
  type        = string
  description = "Short lowercase prefix for resource names (must be globally unique where required)."
  default     = "oidclab"

  validation {
    condition     = can(regex("^[a-z][a-z0-9]{2,7}$", var.prefix))
    error_message = "prefix must be 3-8 lowercase alphanumeric characters starting with a letter."
  }
}

variable "github_org" {
  type        = string
  description = "GitHub organization or username that owns the lab repository."
}

variable "github_repo" {
  type        = string
  description = "GitHub repository name for OIDC federated credential subject."
  default     = "azure-workload-identity-lab"
}

variable "github_environment" {
  type        = string
  description = "GitHub environment name — must match federated credential subject exactly (case-sensitive)."
  default     = "production"
}

variable "sql_admin_login" {
  type        = string
  description = "SQL admin login used only for initial bootstrap (not used by the Function App)."
  default     = "sqladmin"
}

variable "sql_admin_password" {
  type        = string
  description = "SQL admin password for bootstrap only."
  sensitive   = true
}

variable "enable_sentinel" {
  type        = bool
  description = "Enable Microsoft Sentinel on the Log Analytics workspace."
  default     = true
}

variable "simulate_misconfig" {
  type        = bool
  description = "Create an unsafe pull_request federated credential on the runtime MI for incident-response practice."
  default     = false
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to all lab resources."
  default = {
    project     = "azure-workload-identity-lab"
    environment = "lab"
    managed_by  = "terraform"
  }
}
