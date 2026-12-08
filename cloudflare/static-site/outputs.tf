output "version_id" {
  description = "ID of the uploaded version. Pass it as published_version_id to publish it later or to roll back to it."
  value       = cloudflare_worker_version.this.id
}

output "version_urls" {
  description = "Addresses that always serve the uploaded version, whether or not it is published."
  value       = cloudflare_worker_version.this.urls
}

output "published_version_id" {
  description = "ID of the version that this configuration publishes. Null when it publishes none."
  value       = one(cloudflare_workers_deployment.this[*].versions[0].version_id)
}

output "workers_dev_url" {
  description = "The site's workers.dev address. The site answers there only while workers_dev_enabled is true."
  value       = cloudflare_worker.this.subdomain.url
}
