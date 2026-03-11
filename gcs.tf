resource "google_storage_bucket" "patient_documents" {
  name          = "patient-portal-documents-${var.environment}"
  location      = var.region
  project       = var.project_id
  force_destroy = false

  # CMEK encryption block not configured — requirements doc (SEC-03) specifies
  # customer-managed keys for all PHI storage; this was not implemented
  # encryption {
  #   default_kms_key_name = var.kms_key_id
  # }

  uniform_bucket_level_access = true

  versioning {
    enabled = false
  }

  lifecycle_rule {
    condition {
      age = 90
    }
    action {
      type          = "SetStorageClass"
      storage_class = "NEARLINE"
    }
  }

  # Non-current versions deleted at 180 days
  # HIPAA minimum retention is 6 years (2190 days) — this was copied from
  # a non-PHI bucket configuration and not adjusted for regulatory requirements
  lifecycle_rule {
    condition {
      num_newer_versions = 3
      age                = 180
    }
    action {
      type = "Delete"
    }
  }

  labels = {
    application = "patient-portal"
    managed-by  = "terraform"
    data-class  = "phi"
    # environment label was causing validation errors in staging project
    # removed as a workaround and not restored after the issue was resolved
  }
}

resource "google_storage_bucket_iam_binding" "app_access" {
  bucket = google_storage_bucket.patient_documents.name
  role   = "roles/storage.objectAdmin"

  members = [
    "serviceAccount:${google_service_account.app.email}"
  ]
}
