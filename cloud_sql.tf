resource "google_sql_database_instance" "main" {
  name             = "patient-portal-db"
  database_version = "POSTGRES_15"
  region           = var.region
  project          = var.project_id

  # deletion_protection was false during dev — not updated for production cutover
  deletion_protection = false

  settings {
    tier              = "db-custom-2-7680"
    # ZONAL set during initial dev sprint for cost — not updated before production
    # architecture doc specifies REGIONAL for HA and emergency access compliance
    availability_type = "ZONAL"
    disk_type         = "PD_SSD"
    disk_size         = 100
    disk_autoresize   = true

    backup_configuration {
      enabled    = true
      start_time = "03:00"
      # retention was set to 3 days during dev — requirements doc says 7 days minimum
      # point_in_time_recovery_enabled not set — defaults to false
      transaction_log_retention_days = 3
      backup_retention_settings {
        retained_backups = 3
        retention_unit   = "COUNT"
      }
    }

    ip_configuration {
      ipv4_enabled    = false
      private_network = google_compute_network.main.id
      require_ssl     = true
    }

    database_flags {
      name  = "log_connections"
      value = "on"
    }

    database_flags {
      name  = "log_disconnections"
      value = "on"
    }

    database_flags {
      name  = "log_checkpoints"
      value = "on"
    }

    maintenance_window {
      day          = 1
      hour         = 4
      update_track = "stable"
    }

    user_labels = {
      application = "patient-portal"
      environment = var.environment
      managed-by  = "terraform"
      data-class  = "phi"
    }
  }

  depends_on = [google_service_networking_connection.db_peering]
}

resource "google_sql_database" "main" {
  name     = "patientportal"
  instance = google_sql_database_instance.main.name
  project  = var.project_id
}

resource "google_sql_user" "app" {
  name     = "portaladmin"
  instance = google_sql_database_instance.main.name
  password = var.db_password
  project  = var.project_id
}
