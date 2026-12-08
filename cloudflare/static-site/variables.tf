variable "cloudflare_account_id" {
  description = "ID of the Cloudflare account that owns the site."
  type        = string
}

variable "site_name" {
  description = "Name of the Worker that serves the site. It is also the first part of the site's workers.dev address."
  type        = string
  nullable    = false

  validation {
    condition     = length(var.site_name) <= 63 && can(regex("^[a-z0-9]([-a-z0-9]*[a-z0-9])?$", var.site_name))
    error_message = "Use a DNS label of up to 63 characters for site_name."
  }
}

variable "directory" {
  description = "Path to the directory that holds the site's files. Every file in it is uploaded and served."
  type        = string
  nullable    = false
}

variable "headers" {
  description = "Header rules in Cloudflare's _headers format. Pass them here, not as a file in the directory."
  type        = string
  default     = null
}

variable "hostname" {
  description = "Fully qualified public hostname of the site. Leave null to use the workers.dev address only."
  type        = string
  default     = null
}

variable "cloudflare_zone_id" {
  description = "ID of the Cloudflare zone containing the hostname. Required when hostname is set."
  type        = string
  default     = null

  validation {
    condition     = var.hostname == null || var.cloudflare_zone_id != null
    error_message = "Set cloudflare_zone_id when hostname is set."
  }
}

variable "publish" {
  description = "Whether the uploaded version receives the site's traffic. Set to false to check it first."
  type        = bool
  default     = true
  nullable    = false
}

variable "published_version_id" {
  description = "ID of an earlier version that receives the site's traffic while publish is false."
  type        = string
  default     = null

  validation {
    condition     = var.published_version_id == null || !var.publish
    error_message = "Set publish to false when published_version_id is set."
  }
}

variable "version_tag" {
  description = "Label stored with the uploaded version, such as a commit ID. A new label uploads a new version."
  type        = string
  default     = null

  validation {
    condition     = var.version_tag == null || length(var.version_tag) <= 100
    error_message = "Use at most 100 characters for version_tag."
  }
}

variable "workers_dev_enabled" {
  description = "Whether the site also answers at its workers.dev address."
  type        = bool
  default     = true
  nullable    = false
}

variable "version_urls_enabled" {
  description = "Whether each uploaded version gets its own workers.dev address for a check before publishing."
  type        = bool
  default     = true
  nullable    = false
}

variable "not_found_handling" {
  description = "What a request that matches no file gets: 404-page, single-page-application or none."
  type        = string
  default     = "404-page"
  nullable    = false

  validation {
    condition     = contains(["404-page", "single-page-application", "none"], var.not_found_handling)
    error_message = "Set not_found_handling to 404-page, single-page-application or none."
  }
}

variable "compatibility_date" {
  description = "Date of the Workers runtime behavior that the site uses. A new date uploads a new version."
  type        = string
  default     = "2026-12-01"
  nullable    = false
}
