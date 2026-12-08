resource "cloudflare_worker" "this" {
  account_id = var.cloudflare_account_id
  name       = var.site_name

  subdomain = {
    enabled          = var.workers_dev_enabled
    previews_enabled = var.version_urls_enabled
  }
}

# A version cannot change after it is uploaded. A change to the files, the headers, the tag or the
# settings below uploads a new version. Cloudflare keeps the earlier versions, and so does a destroy
# of this resource: only the removal of the Worker deletes them.
resource "cloudflare_worker_version" "this" {
  account_id         = var.cloudflare_account_id
  worker_id          = cloudflare_worker.this.id
  compatibility_date = var.compatibility_date

  annotations = var.version_tag == null ? null : { workers_tag = var.version_tag }

  assets = {
    directory = var.directory

    config = {
      html_handling      = "auto-trailing-slash"
      not_found_handling = var.not_found_handling
    }
  }

  # Cloudflare reads header rules from a module with this name. A _headers file among the assets
  # would be served as a page.
  modules = var.headers == null ? null : [
    {
      name           = "_headers"
      content_type   = "text/plain"
      content_base64 = base64encode(var.headers)
    },
  ]
}

# The provider does not remove a deployment from Cloudflare. When this resource leaves the state, the
# version that was deployed last keeps the site's traffic.
resource "cloudflare_workers_deployment" "this" {
  count = var.publish || var.published_version_id != null ? 1 : 0

  account_id  = var.cloudflare_account_id
  script_name = cloudflare_worker.this.name
  strategy    = "percentage"

  versions = [
    {
      percentage = 100
      version_id = var.publish ? cloudflare_worker_version.this.id : var.published_version_id
    },
  ]
}

resource "cloudflare_workers_custom_domain" "this" {
  count = var.hostname == null ? 0 : 1

  account_id = var.cloudflare_account_id
  zone_id    = var.cloudflare_zone_id
  hostname   = var.hostname
  service    = cloudflare_worker.this.name
}
