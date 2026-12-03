variable "cloudflare_account_id" {
  description = "ID of the Cloudflare account that owns the tunnel."
  type        = string
}

variable "cloudflare_zone_id" {
  description = "ID of the Cloudflare zone containing the public hostname."
  type        = string
}

variable "namespace" {
  description = "Kubernetes namespace in which to run the connector."
  type        = string
}

variable "tunnel_name" {
  description = "Name of the Cloudflare tunnel, also used to name its Kubernetes resources."
  type        = string
  nullable    = false

  validation {
    condition     = length(var.tunnel_name) <= 63 && can(regex("^[a-z0-9]([-a-z0-9]*[a-z0-9])?$", var.tunnel_name))
    error_message = "Use a Kubernetes DNS label of up to 63 characters for tunnel_name."
  }
}

variable "hostname" {
  description = "Fully qualified public hostname for the DNS record and tunnel route."
  type        = string
}

variable "origin_service" {
  description = "Origin URL reachable from the connector pods."
  type        = string
}

variable "replicas" {
  description = "Number of cloudflared connector pods."
  type        = number
  default     = 1
  nullable    = false

  validation {
    condition     = var.replicas >= 1 && var.replicas == floor(var.replicas)
    error_message = "Set replicas to a positive integer."
  }
}
