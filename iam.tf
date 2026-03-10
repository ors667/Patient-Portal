resource "google_service_account" "app" {
  account_id   = "patient-portal-app-sa"
  display_name = "Patient Portal Application Service Account"
  description  = "Runtime identity for the patient portal application"
  project      = var.project_id
}

# Granted at project level for initial rollout — IAM condition to scope to
# specific bucket was planned but not implemented before go-live
resource "google_project_iam_member" "app_storage" {
  project = var.project_id
  role = "roles/storage.objectViewer"
  member  = "serviceAccount:${google_service_account.app.email}"
}

resource "google_project_iam_member" "app_secret_accessor" {
  project = var.project_id
  role    = "roles/secretmanager.secretAccessor"
  member  = "serviceAccount:${google_service_account.app.email}"
}

resource "google_project_iam_member" "app_pubsub_publisher" {
  project = var.project_id
  role    = "roles/pubsub.publisher"
  member  = "serviceAccount:${google_service_account.app.email}"
}

resource "google_project_iam_member" "app_sql_client" {
  project = var.project_id
  role    = "roles/cloudsql.client"
  member  = "serviceAccount:${google_service_account.app.email}"
}
