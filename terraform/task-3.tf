resource "kubernetes_pod_v1" "http_client" {
  metadata {
    name      = "http-client"
    namespace = "default"
    labels = {
      role = "http-client"
    }
  }

  spec {
    container {
      name  = "client"
      image = "curlimages/curl"
      command = ["sleep", "3600"]
    }
  }
}

resource "kubernetes_network_policy" "allow_client" {
  metadata {
    name      = "allow-http-client"
    namespace = "t3"
  }

  spec {
    pod_selector {
      match_labels = {
        app = "task-3"
      }
    }

    policy_types = ["Ingress"]

    ingress {
      from {
        namespace_selector {
          match_labels = {
            "kubernetes.io/metadata.name" = "default"
          }
        }
        pod_selector {
          match_labels = {
            role = "http-client"
          }
        }
      }
      ports {
        port     = 80
        protocol = "TCP"
      }
    }
  }
}
