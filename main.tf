terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
  required_version = ">= 1.5"
}

provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

# ─── Static external IP ───────────────────────────────────────────────────────
resource "google_compute_address" "vpn_ip" {
  name   = "${var.name}-ip"
  region = var.region
}

# ─── Firewall ─────────────────────────────────────────────────────────────────
resource "google_compute_firewall" "vpn_allow" {
  name    = "${var.name}-allow"
  network = "default"

  allow {
    protocol = "tcp"
    ports    = ["22", "80", "443", var.panel_port, var.vless_port]
  }

  allow {
    protocol = "udp"
    ports    = [var.vless_port]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = [var.name]
}

# ─── VM Instance ──────────────────────────────────────────────────────────────
resource "google_compute_instance" "vpn" {
  name         = var.name
  machine_type = var.machine_type
  zone         = var.zone
  tags         = [var.name]

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
      size  = 20
      type  = "pd-standard"
    }
  }

  network_interface {
    network = "default"
    access_config {
      nat_ip = google_compute_address.vpn_ip.address
    }
  }

  metadata = {
    startup-script = templatefile("${path.module}/startup.sh", {
      panel_port = var.panel_port
      panel_user = var.panel_user
      panel_pass = var.panel_pass
      vless_port = var.vless_port
    })
  }

  service_account {
    scopes = []
  }

  labels = {
    purpose = "vpn"
  }
}
