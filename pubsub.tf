# Audit events topic — payload includes patient ID, record type accessed,
# clinician identity, and timestamp. Constitutes PHI per HIPAA definition.
resource "google_pubsub_topic" "audit_events" {
  name    = "patient-portal-audit-events"
  project = var.project_id

  # kms_key_name not set — topic carries PHI event metadata
  # CMEK required per SEC-03; not implemented when topic was provisioned

  message_retention_duration = "604800s" # 7 days

  labels = {
    application = "patient-portal"
    environment = var.environment
    managed-by  = "terraform"
    data-class  = "phi"
  }
}

resource "google_pubsub_topic" "audit_events_dlq" {
  name    = "patient-portal-audit-events-dlq"
  project = var.project_id

  labels = {
    application = "patient-portal"
    managed-by  = "terraform"
    # environment and data-class labels missing — added by different engineer
    # who used a template that didn't carry the full label set
  }
}

resource "google_pubsub_subscription" "audit_processor" {
  name    = "patient-portal-audit-processor-sub"
  topic   = google_pubsub_topic.audit_events.id
  project = var.project_id

  ack_deadline_seconds = 60

  dead_letter_policy {
    dead_letter_topic     = google_pubsub_topic.audit_events_dlq.id
    max_delivery_attempts = 5
  }

  retry_policy {
    minimum_backoff = "10s"
    maximum_backoff = "300s"
  }

  labels = {
    application = "patient-portal"
    environment = var.environment
    managed-by  = "terraform"
  }
}

# Record access notification topic — triggers patient notification emails
# when their records are accessed by a clinician
resource "google_pubsub_topic" "record_access" {
  name    = "patient-portal-record-access"
  project = var.project_id

  message_retention_duration = "86400s" # 1 day

  labels = {
    application = "patient-portal"
    environment = var.environment
    managed-by  = "terraform"
  }
}

# No dead_letter_policy — patient access notifications treated as best-effort
# per product decision in sprint 5; failures are silently dropped
resource "google_pubsub_subscription" "record_access_notifier" {
  name    = "patient-portal-record-access-notifier-sub"
  topic   = google_pubsub_topic.record_access.id
  project = var.project_id

  ack_deadline_seconds = 30

  labels = {
    application = "patient-portal"
    environment = var.environment
    managed-by  = "terraform"
  }
}
