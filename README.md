# terraform

## Cloudflare Tunnel

The [Cloudflare Tunnel module](cloudflare/tunnel) routes a public hostname to an HTTP service through Kubernetes. Configure the Cloudflare and Kubernetes providers in the calling configuration. The module requires Cloudflare provider 5 or later and Kubernetes provider 3 or later.

```hcl
module "tunnel" {
  source = "git::https://github.com/artdolya/terraform.git//cloudflare/tunnel?ref=0.0.2"

  cloudflare_account_id = var.cloudflare_account_id
  cloudflare_zone_id    = var.cloudflare_zone_id
  namespace             = "example"
  tunnel_name           = "example-web"
  hostname              = "www.example.com"
  origin_service        = "http://web.example.svc.cluster.local:80"
}
```

The namespace must already exist. The module creates the proxied DNS record after the connector is ready. The optional `replicas` input defaults to one. Set it to two or more for rolling updates.

## Cloudflare static site

The [Cloudflare static site module](cloudflare/static-site) uploads a directory of files to Cloudflare and serves it as a website, with no server to run. Configure the Cloudflare provider in the calling configuration. The module requires Terraform 1.9 or later and Cloudflare provider 5.30 or later.

```hcl
module "site" {
  source = "git::https://github.com/artdolya/terraform.git//cloudflare/static-site?ref=0.0.4"

  cloudflare_account_id = var.cloudflare_account_id
  cloudflare_zone_id    = var.cloudflare_zone_id
  site_name             = "example-site"
  directory             = "${path.root}/site"
  hostname              = "www.example.com"
}
```

Every file in the directory is uploaded and served, so keep only public files there. The zone that contains the hostname must be active in the account. Without `hostname`, the site answers only at its `workers.dev` address, which the `workers_dev_url` output reports.

Each change to the files uploads a new version. Cloudflare keeps the earlier versions until the site itself is destroyed.

| Input | Default | Use |
| --- | --- | --- |
| `headers` | none | Response header rules in Cloudflare's [`_headers` format](https://developers.cloudflare.com/workers/static-assets/headers/). A `_headers` file in the directory is served as a page, not read as rules. |
| `not_found_handling` | `404-page` | `404-page` answers an unknown path with the nearest `404.html` and status 404. `single-page-application` answers with `index.html`. `none` answers with an empty 404. |
| `version_tag` | none | A label for the uploaded version, such as a commit ID. |
| `workers_dev_enabled` | `true` | Set it to `false` when the site should answer at its hostname only. |

### Check a version before publishing it

1. Apply with `publish = false`. The module uploads the new version and leaves the published one in place. The `version_urls` output lists the addresses that serve only the new version.
2. Check the new version at one of those addresses.
3. Apply again with the same files and `publish = true`.

Version addresses are public to anyone who knows them. Set `version_urls_enabled` to `false` to switch them off.

To roll back, apply with `publish = false` and set `published_version_id` to the `version_id` output of an earlier apply.

While `publish` is `false` and `published_version_id` is not set, the module manages no deployment. Cloudflare then keeps serving the version that was published last.

## Versions

Pin module sources to a release tag. Each merge into `master` publishes the next `major.minor.patch` version. Pull requests from branches in this repository receive temporary tags that are cleaned up after merge. Existing consumers can continue to use the original module paths and the `v1` and `v2` tags.

## Terraform plan action

```yaml
    - name: Build Terraform Plan
      uses: artdolya/terraform/actions/plan@master
```
