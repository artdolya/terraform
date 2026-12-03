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

## Versions

Pin module sources to a release tag. Each merge into `master` publishes the next `major.minor.patch` version. Pull requests from branches in this repository receive temporary tags that are cleaned up after merge. Existing consumers can continue to use the original module paths and the `v1` and `v2` tags.

## Terraform plan action

```yaml
    - name: Build Terraform Plan
      uses: artdolya/terraform/actions/plan@master
```
