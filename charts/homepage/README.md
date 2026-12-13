# Homepage

A Helm chart for deploying [Homepage](https://gethomepage.dev/) (`ghcr.io/gethomepage/homepage`) on Kubernetes. This chart configures Homepage with GitOps configuration synchronization via `git-sync`, multi-file YAML merging (`services/*.yaml` and `bookmarks/*.yaml`) via a `yq` init container, Traefik Gateway API routing, Vault-backed self-signed Root CA trust injection (`NODE_EXTRA_CA_CERTS`), Vault-backed widget secret injection (`HOMEPAGE_VAR_*`), and optional Kubernetes/Gateway API RBAC.

## Key Features

- **GitOps Multi-File Config Sync**: Built-in `git-sync` + `yq` init containers pull your config repository and merge `services/*.yaml` and `bookmarks/*.yaml` in lexical order into `/app/config/services.yaml` and `/app/config/bookmarks.yaml`.
- **Fallback Config Mode**: When `configSync.enabled` is `false`, renders a minimal valid configuration from a ConfigMap.
- **Gateway API Routing**: Leverages Traefik and Kubernetes Gateway API's `HTTPRoute` with automatic HTTP-to-HTTPS redirection and TLS routing.
- **Root CA Trust Injection**: Retrieves custom self-signed Root CA certificates from HashiCorp Vault via External Secrets Operator and sets `NODE_EXTRA_CA_CERTS` so Homepage widgets and `git-sync` trust internal services.
- **Vault Widget Secrets (`HOMEPAGE_VAR_*`)**: Syncs one or more Vault secrets via External Secrets Operator (`widgetSecrets`) and injects them via `envFrom` without storing tokens in Git.
- **Kubernetes Integration**: Optional `ServiceAccount`, `ClusterRole`, and `ClusterRoleBinding` granting read-only access to cluster nodes, pods, metrics (`metrics.k8s.io`), Ingresses, Traefik `IngressRoute`s, and Gateway API `HTTPRoute`s/`Gateway`s.
- **Host Header & Health Probes**: Automatically sets `HOMEPAGE_ALLOWED_HOSTS` from `MY_POD_IP`, `gateway.rootUrl`, and `homepage.extraAllowedHosts`, with `/api/healthcheck` probes.

## Getting Started

### Prerequisites

- A Kubernetes cluster (v1.24+)
- Helm 3.x installed
- [Gateway API](https://gateway-api.sigs.k8s.io/) CRDs and Traefik (or another compatible Gateway provider) installed
- [External Secrets Operator](https://external-secrets.io/) and access to a HashiCorp Vault instance (if `selfSingedRootCA.enabled` is `true` or `widgetSecrets` is non-empty)

### Installation

1. Configure your options in `charts/homepage/values.yaml` (or create a custom values file such as `prod-values.yaml`).
2. Install the chart:
   ```bash
   helm upgrade --install homepage ./charts/homepage \
     --namespace homepage \
     --create-namespace
   ```

## Multi-file Config Repository Layout

When `configSync.enabled` is `true`, the `merge-config` init container expects a repository structured like:

```text
├── settings.yaml
├── widgets.yaml
├── kubernetes.yaml       # optional
├── custom.css            # optional
├── custom.js             # optional
├── icons/                # optional custom icons (mounted at /app/public/icons)
├── images/               # optional background images (mounted at /app/public/images)
├── services/
│   ├── 01-core.yaml
│   ├── 02-monitoring.yaml
│   └── ...
└── bookmarks/
    ├── 01-homelab.yaml
    └── ...
```

Each file in `services/` and `bookmarks/` must be a top-level YAML list of groups. They are merged in sorted filename order into `/app/config/services.yaml` and `/app/config/bookmarks.yaml`.

## Configuration

| Parameter | Description | Default |
| :--- | :--- | :--- |
| `homepage.image.repository` | Homepage container image repository | `ghcr.io/gethomepage/homepage` |
| `homepage.image.tag` | Homepage container image tag | `v2.10.0` |
| `homepage.logTargets` | Homepage `LOG_TARGETS` setting (`stdout`, `file`, `default`) | `stdout` |
| `homepage.extraAllowedHosts` | Additional allowed hostnames for `HOMEPAGE_ALLOWED_HOSTS` | `[]` |
| `homepage.extraEnv` | Extra environment variables for the Homepage container | `[]` |
| `gitSyncImage.repository` | Git-sync container image repository | `k8s.gcr.io/git-sync/git-sync` |
| `gitSyncImage.tag` | Git-sync container image tag | `v3.6.3` |
| `yqImage.repository` | `yq` container image repository for multi-file merge | `mikefarah/yq` |
| `yqImage.tag` | `yq` container image tag | `4.49.2` |
| `configSync.enabled` | Enable config synchronization and merging via init containers | `true` |
| `configSync.gitRepo` | Remote Git repository URL containing Homepage config | `https://github.com/your-username/homepage-config.git` |
| `configSync.gitBranch` | Git branch to sync config from | `main` |
| `configSync.gitInterval` | Git-sync wait interval config value | `60` |
| `kubernetes.enabled` | Create ServiceAccount, ClusterRole, and ClusterRoleBinding | `true` |
| `kubernetes.gatewayApi` | Include `gateway.networking.k8s.io` permissions in ClusterRole | `true` |
| `gateway.enabled` | Enable Kubernetes Gateway API `HTTPRoute` | `true` |
| `gateway.rootUrl` | Hostname/root URL for Homepage | `https://homepage.example.com` |
| `gateway.gatewayName` | Name of the parent Gateway | `traefik-gateway` |
| `gateway.gatewayNamespace` | Namespace of the parent Gateway | `traefik` |
| `gateway.allowHttp` | Allow unencrypted HTTP traffic (disables redirect) | `false` |
| `selfSingedRootCA.enabled` | Mount a custom self-signed Root CA cert (`NODE_EXTRA_CA_CERTS`) | `true` |
| `selfSingedRootCA.ClusterSecretStoreName` | Name of the ClusterSecretStore for Root CA | `hcp-vault-secret-store` |
| `selfSingedRootCA.kvName` | Vault KV path for Root CA | `keyvault/self-signed-root-ca` |
| `selfSingedRootCA.certificateProperty` | Secret property containing the certificate | `certificate` |
| `resources.requests.cpu` | CPU request for the Homepage pod | `100m` |
| `resources.requests.memory` | Memory request for the Homepage pod | `256Mi` |
| `resources.limits.cpu` | CPU limit for the Homepage pod | `500m` |
| `resources.limits.memory` | Memory limit for the Homepage pod | `512Mi` |
| `widgetSecrets` | List of ESO secret mappings for `{{HOMEPAGE_VAR_*}}` widget placeholders | `[]` |

### `widgetSecrets` Examples

1. **Extract all `HOMEPAGE_VAR_*` keys from a single Vault secret:**
   ```yaml
   widgetSecrets:
     - name: widgets
       ClusterSecretStoreName: "kv-infrastructure"
       kvName: "Homepage/Widgets"
   ```

2. **Map individual properties from existing Vault secrets:**
   ```yaml
   widgetSecrets:
     - name: immich
       ClusterSecretStoreName: "kv-infrastructure"
       kvName: "Immich/API"
       data:
         - secretKey: HOMEPAGE_VAR_IMMICH_API_KEY
           property: api_key
   ```
