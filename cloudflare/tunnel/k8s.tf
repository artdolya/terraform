locals {
  connector_labels = {
    "app.kubernetes.io/name"     = "cloudflared"
    "app.kubernetes.io/instance" = var.tunnel_name
  }
}

resource "kubernetes_secret_v1" "cloudflared_token" {
  metadata {
    name      = "${var.tunnel_name}-tunnel-token"
    namespace = var.namespace
  }

  data = {
    token = data.cloudflare_zero_trust_tunnel_cloudflared_token.this.token
  }
}

resource "kubernetes_deployment_v1" "cloudflared" {
  metadata {
    name      = "${var.tunnel_name}-cloudflared"
    namespace = var.namespace
    labels    = local.connector_labels
  }

  wait_for_rollout = true

  spec {
    replicas = var.replicas

    strategy {
      type = var.replicas == 1 ? "Recreate" : "RollingUpdate"
    }

    selector {
      match_labels = local.connector_labels
    }

    template {
      metadata {
        labels = local.connector_labels
        annotations = {
          "tunnel-secret-version" = kubernetes_secret_v1.cloudflared_token.metadata[0].resource_version
        }
      }

      spec {
        automount_service_account_token = false

        container {
          name  = "cloudflared"
          image = "cloudflare/cloudflared:2026.11.2"
          args  = ["tunnel", "--no-autoupdate", "--protocol", "http2", "--metrics", "0.0.0.0:2000", "run"]

          env {
            name = "TUNNEL_TOKEN"
            value_from {
              secret_key_ref {
                name = kubernetes_secret_v1.cloudflared_token.metadata[0].name
                key  = "token"
              }
            }
          }

          port {
            name           = "metrics"
            container_port = 2000
          }

          readiness_probe {
            http_get {
              path = "/ready"
              port = "metrics"
            }
          }
        }
      }
    }
  }

  depends_on = [cloudflare_zero_trust_tunnel_cloudflared_config.this]
}
