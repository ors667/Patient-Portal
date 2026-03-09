resource "google_compute_security_policy" "main" {
  name    = "patient-portal-security-policy"
  project = var.project_id

  rule {
    action      = "deny(403)"
    priority    = 1000
    description = "OWASP SQLi protection"
    match {
      expr {
        expression = "evaluatePreconfiguredExpr('sqli-v33-stable')"
      }
    }
  }

  rule {
    action      = "deny(403)"
    priority    = 1001
    description = "OWASP XSS protection"
    match {
      expr {
        expression = "evaluatePreconfiguredExpr('xss-v33-stable')"
      }
    }
  }

  rule {
    action      = "deny(403)"
    priority    = 1002
    description = "Remote file inclusion protection"
    match {
      expr {
        expression = "evaluatePreconfiguredExpr('rfi-v33-stable')"
      }
    }
  }

  # Rate limiting rule was captured in SEC-12 but not implemented when
  # Cloud Armor was added in sprint 4 — different engineer, missed the ticket
  # default allow
  rule {
    action      = "allow"
    priority    = 2147483647
    description = "Default allow"
    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }
  }

  # no labels block — resource added after the initial labeling pass in sprint 3
}
