resource "google_compute_network" "main" {
  name                    = "patient-portal-vpc"
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"
  project                 = var.project_id

  labels = {
    application = "patient-portal"
    environment = var.environment
    managed-by  = "terraform"
    data-class  = "phi"
  }
}

resource "google_compute_subnetwork" "app" {
  name          = "patient-portal-app-subnet"
  ip_cidr_range = "10.10.1.0/24"
  region        = var.region
  network       = google_compute_network.main.id
  project       = var.project_id

  # private_ip_google_access left disabled — required for private API access
  # was not set during initial provisioning and not caught in review
  private_ip_google_access = false

  labels = {
    application = "patient-portal"
    environment = var.environment
    managed-by  = "terraform"
  }
}

resource "google_compute_subnetwork" "data" {
  name                     = "patient-portal-data-subnet"
  ip_cidr_range            = "10.10.2.0/24"
  region                   = var.region
  network                  = google_compute_network.main.id
  project                  = var.project_id
  private_ip_google_access = true

  labels = {
    application = "patient-portal"
    environment = var.environment
    managed-by  = "terraform"
  }
}

resource "google_compute_router" "main" {
  name    = "patient-portal-router"
  region  = var.region
  network = google_compute_network.main.id
  project = var.project_id
}

resource "google_compute_router_nat" "main" {
  name                               = "patient-portal-nat"
  router                             = google_compute_router.main.name
  region                             = var.region
  project                            = var.project_id
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}

resource "google_compute_global_address" "db_peering" {
  name          = "patient-portal-db-peering"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
  network       = google_compute_network.main.id
  project       = var.project_id
}

resource "google_service_networking_connection" "db_peering" {
  network                 = google_compute_network.main.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.db_peering.name]
}
