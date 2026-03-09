variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "europe-north1" # Финляндия
}

variable "zone" {
  description = "GCP zone"
  type        = string
  default     = "europe-north1-a"
}

variable "name" {
  description = "Prefix for all resources"
  type        = string
  default     = "vless-vpn"
}

variable "machine_type" {
  description = "GCE machine type"
  type        = string
  default     = "e2-micro" # Free tier в us-* регионах, минимальный в EU
}

variable "panel_port" {
  description = "Port for 3x-ui web panel"
  type        = string
  default     = "2053"
}

variable "panel_user" {
  description = "3x-ui admin username"
  type        = string
  default     = "admin"
}

variable "panel_pass" {
  description = "3x-ui admin password — ОБЯЗАТЕЛЬНО СМЕНИ!"
  type        = string
  sensitive   = true
}

variable "vless_port" {
  description = "VLESS inbound port"
  type        = string
  default     = "443"
}
