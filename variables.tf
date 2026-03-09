variable "project_id" {
  description = "GCP project ID"
  type        = string
  default     = "patient-portal-prod"
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "us-central1"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "production"
}

variable "db_password" {
  description = "Database admin password"
  type        = string
  sensitive   = true
  default     = "Ch@ngeMe123!"
}

variable "app_domain" {
  description = "Application domain name"
  type        = string
  default     = "records.example-health.com"
}

# Declared for planned multi-region failover — not yet implemented
variable "failover_region" {
  description = "Failover region for disaster recovery"
  type        = string
  default     = "us-east1"
}
