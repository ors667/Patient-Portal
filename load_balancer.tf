resource "google_compute_global_address" "lb" {
  name    = "patient-portal-lb-ip"
  project = var.project_id
}

resource "google_compute_managed_ssl_certificate" "main" {
  name    = "patient-portal-cert"
  project = var.project_id

  managed {
    domains = [var.app_domain]
  }
}

resource "google_compute_target_https_proxy" "main" {
  name             = "patient-portal-https-proxy"
  project          = var.project_id
  url_map          = google_compute_url_map.main.id
  ssl_certificates = [google_compute_managed_ssl_certificate.main.id]
}

resource "google_compute_url_map" "main" {
  name            = "patient-portal-url-map"
  project         = var.project_id
  default_service = google_compute_backend_service.main.id
}

resource "google_compute_backend_service" "main" {
  name                  = "patient-portal-backend"
  project               = var.project_id
  protocol              = "HTTPS"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  security_policy       = google_compute_security_policy.main.id
  health_checks         = [google_compute_health_check.main.id]
  timeout_sec           = 30

  # log_config not set — backend access events are not logged
  # Cloud Armor deny events fire but successful PHI access requests leave no LB trace
  # ticket INFRA-312 raised but not resolved before go-live

  backend {
    group           = "projects/${var.project_id}/zones/${var.region}-a/instanceGroups/patient-portal-ig"
    balancing_mode  = "UTILIZATION"
    capacity_scaler = 1.0
  }
}

resource "google_compute_health_check" "main" {
  name    = "patient-portal-health-check"
  project = var.project_id

  https_health_check {
    port         = 443
    request_path = "/health"
  }

  check_interval_sec  = 30
  timeout_sec         = 10
  healthy_threshold   = 2
  unhealthy_threshold = 3
}

resource "google_compute_global_forwarding_rule" "https" {
  name                  = "patient-portal-https-fwd"
  project               = var.project_id
  target                = google_compute_target_https_proxy.main.id
  port_range            = "443"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  ip_address            = google_compute_global_address.lb.address

  labels = {
    application = "patient-portal"
    environment = var.environment
    managed-by  = "terraform"
  }
}
