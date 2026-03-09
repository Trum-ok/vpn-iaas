output "vm_external_ip" {
  description = "Публичный IP сервера"
  value       = google_compute_address.vpn_ip.address
}

output "panel_url" {
  description = "URL веб-панели 3x-ui"
  value       = "https://${google_compute_address.vpn_ip.address}:${var.panel_port}"
}

output "ssh_command" {
  description = "Команда для SSH"
  value       = "gcloud compute ssh ${var.name} --zone=${var.zone}"
}
