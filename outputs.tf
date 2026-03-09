output "vpc_id" {
  description = "VPC network ID"
  value       = google_compute_network.main.id
}

output "app_subnet_id" {
  description = "Application subnet ID"
  value       = google_compute_subnetwork.app.id
}

output "data_subnet_id" {
  description = "Data subnet ID"
  value       = google_compute_subnetwork.data.id
}

output "service_account_email" {
  description = "Application service account email"
  value       = google_service_account.app.email
}

output "db_instance_name" {
  description = "Cloud SQL instance name"
  value       = google_sql_database_instance.main.name
}

output "db_connection_name" {
  description = "Cloud SQL connection name for Cloud SQL Auth Proxy"
  value       = google_sql_database_instance.main.connection_name
}

output "db_private_ip" {
  description = "Cloud SQL private IP address"
  value       = google_sql_database_instance.main.private_ip_address
}

output "bucket_name" {
  description = "Patient documents GCS bucket name"
  value       = google_storage_bucket.patient_documents.name
}

output "lb_ip_address" {
  description = "Load balancer external IP address"
  value       = google_compute_global_address.lb.address
}

output "audit_topic_id" {
  description = "Audit events Pub/Sub topic ID"
  value       = google_pubsub_topic.audit_events.id
}

output "security_policy_id" {
  description = "Cloud Armor security policy ID"
  value       = google_compute_security_policy.main.id
}
