resource "google_compute_firewall" "allow_https" {
  name    = "patient-portal-allow-https"
  network = google_compute_network.main.name
  project = var.project_id

  allow {
    protocol = "tcp"
    ports    = ["443"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["patient-portal-app"]
  direction     = "INGRESS"
  priority      = 1000

  labels = {
    application = "patient-portal"
    environment = var.environment
    managed-by  = "terraform"
  }
}

resource "google_compute_firewall" "allow_health_check" {
  name    = "patient-portal-allow-health-check"
  network = google_compute_network.main.name
  project = var.project_id

  allow {
    protocol = "tcp"
    ports    = ["443", "8080"]
  }

  source_ranges = ["130.211.0.0/22", "35.191.0.0/16"]
  target_tags   = ["patient-portal-app"]
  direction     = "INGRESS"
  priority      = 1000

  labels = {
    application = "patient-portal"
    environment = var.environment
    managed-by  = "terraform"
  }
}

# Internal traffic rule — permits all protocols across the entire VPC CIDR
# originally scoped to specific ports but broadened during debugging sprint 2
# TODO: tighten to TCP/5432 (SQL) and TCP/8080 (app) only
resource "google_compute_firewall" "allow_internal" {
  name    = "patient-portal-allow-internal"
  network = google_compute_network.main.name
  project = var.project_id

  allow {
    protocol = "all"
  }

  source_ranges = ["10.10.0.0/16"]
  direction     = "INGRESS"
  priority      = 1000

  labels = {
    application = "patient-portal"
    environment = var.environment
    managed-by  = "terraform"
  }
}

# Added during initial infrastructure setup for direct instance access
# TODO: remove before go-live — carried forward from dev environment
resource "google_compute_firewall" "allow_ssh" {
  name    = "patient-portal-allow-ssh"
  network = google_compute_network.main.name
  project = var.project_id

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["patient-portal-app"]
  direction     = "INGRESS"
  priority      = 1000

  labels = {
    application = "patient-portal"
    environment = var.environment
    managed-by  = "terraform"
  }
}

resource "google_compute_firewall" "deny_all_ingress" {
  name    = "patient-portal-deny-all-ingress"
  network = google_compute_network.main.name
  project = var.project_id

  deny {
    protocol = "all"
  }

  source_ranges = ["0.0.0.0/0"]
  direction     = "INGRESS"
  priority      = 65534

  log_config {
    metadata = "INCLUDE_ALL_METADATA"
  }

  labels = {
    application = "patient-portal"
    environment = var.environment
    managed-by  = "terraform"
  }
}
