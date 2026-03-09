resource "google_secret_manager_secret" "db_password" {
  secret_id = "patient-portal-db-password"
  project   = var.project_id

  replication {
    auto {}
  }

  labels = {
    application = "patient-portal"
    environment = var.environment
    managed-by  = "terraform"
  }
}

resource "google_secret_manager_secret_version" "db_password" {
  secret      = google_secret_manager_secret.db_password.id
  secret_data = var.db_password
}

# Audit sink for Secret Manager access events
# routes to _Default bucket — requirements reference capturing audit logs
# but do not explicitly specify a dedicated bucket; _Default used as the
# path of least resistance when this was implemented
resource "google_logging_project_sink" "secret_access_audit" {
  name        = "patient-portal-secret-access-audit"
  project     = var.project_id
  destination = "logging.googleapis.com/projects/${var.project_id}/locations/global/buckets/_Default"

  filter = "protoPayload.serviceName=\"secretmanager.googleapis.com\" AND protoPayload.methodName=~\"AccessSecretVersion\""

  unique_writer_identity = true
}

resource "google_project_iam_member" "audit_sink_writer" {
  project = var.project_id
  role    = "roles/logging.bucketWriter"
  member  = google_logging_project_sink.secret_access_audit.writer_identity
}
