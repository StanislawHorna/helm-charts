# Actual Budget

A Helm chart for deploying Actual Budget, a super fast and privacy-focused local-first personal finance app, on Kubernetes. This chart configures the Actual Budget server with persistent storage, HashiCorp Vault integration via External Secrets Operator, Authentik OAuth/OIDC support, Traefik Gateway API routing, and custom self-signed Root CA trust injection.

## Key Features

- **Personal Finance Management**: Deploys the `actualbudget/actual-server` application with configured startup, readiness, and liveness probes.
- **Authentik OAuth/OIDC Integration**: Optional automated generation and synchronization of OpenID Connect credentials (`ACTUAL_OPENID_*`) with HashiCorp Vault and External Secrets Operator, toggling between `openid` and `password` login modes.
- **Gateway API Routing**: Leverages Traefik and Kubernetes Gateway API's `HTTPRoute` with automatic HTTP-to-HTTPS redirection and secure TLS routing.
- **Persistent Storage**: PersistentVolumeClaim-backed storage mounted at `/data` for budget files and server state.
- **Root CA Trust Injection**: Automatically retrieve and mount custom self-signed Root CA certificates (`NODE_EXTRA_CA_CERTS`) from HashiCorp Vault via External Secrets Operator for trusted TLS connections (e.g., to an internal Authentik provider).

## Getting Started

### Prerequisites

- A Kubernetes cluster (v1.24+)
- Helm 3.x installed
- [External Secrets Operator](https://external-secrets.io/) and access to a HashiCorp Vault instance
- [Gateway API](https://gateway-api.sigs.k8s.io/) CRDs and Traefik (or another compatible Gateway provider) installed

### Installation

1. Clone this repository:

   ```bash
   git clone https://github.com/stanislawhorna/helm-charts.git
   cd helm-charts
   ```

2. Configure your options in `charts/actual-budget/values.yaml` (or provide a custom values file such as `prod-values.yaml`).

3. Install the chart:
   ```bash
   helm upgrade --install actual-budget ./charts/actual-budget \
     --namespace actual-budget \
     --create-namespace
   ```

## Repository Structure

- `charts/actual-budget/`: The primary chart directory.
  - `templates/`: Kubernetes manifests including deployment, service, configmap, PVC, external-secrets, secrets-job, and gateway routing.
  - `values.yaml`: Main configuration settings.
  - `prod-values.yaml`: Production environment override settings.

## Configuration

The following table highlights the core configuration parameters.

| Parameter | Description | Default |
| :--- | :--- | :--- |
| `actualBudget.image.repository` | Actual Budget container image repository | `actualbudget/actual-server` |
| `actualBudget.image.tag` | Actual Budget container image tag | `26.12.0` |
| `gateway.enabled` | Enable Kubernetes Gateway API `HTTPRoute` | `true` |
| `gateway.rootUrl` | Hostname/root URL for the Actual Budget web UI | `https://actual.example.com` |
| `gateway.gatewayName` | Name of the parent Gateway | `traefik-gateway` |
| `gateway.gatewayNamespace` | Namespace of the parent Gateway | `traefik` |
| `gateway.allowHttp` | Allow unencrypted HTTP traffic (disables redirect) | `false` |
| `persistence.enabled` | Enable persistent storage for Actual Budget data | `true` |
| `persistence.data.size` | Size of the data volume | `30Gi` |
| `persistence.data.storageClassName` | Storage class name for the data volume | `local-path-static` |
| `selfSingedRootCA.enabled` | Mount a custom self-signed Root CA cert for SSL/TLS verification | `true` |
| `selfSingedRootCA.ClusterSecretStoreName` | Name of the ClusterSecretStore for Root CA | `hcp-vault-secret-store` |
| `selfSingedRootCA.kvName` | Vault KV path for Root CA | `keyvault/self-signed-root-ca` |
| `selfSingedRootCA.certificateProperty` | Secret property containing the certificate | `certificate` |
| `generateAuthentikOAuthSecrets.enabled` | Enforce OpenID login (`openid`) and generate OAuth/OIDC secrets with Authentik | `false` |
| `generateAuthentikOAuthSecrets.authentikHost` | Base URL of the Authentik instance | `https://authentik.example.com` |
| `generateAuthentikOAuthSecrets.kvPrefix` | Vault KV path prefix for Authentik OAuth secrets | `authentik` |
| `secretsGenerator.kvName` | Target Vault KV name for generated secrets | `k8s` |
| `secretsGenerator.ClusterSecretStoreName` | ClusterSecretStore name for generated secrets | `hcp-vault-secret-store` |
| `resources.requests.cpu` | CPU request for the Actual Budget pod | `100m` |
| `resources.requests.memory` | Memory request for the Actual Budget pod | `256Mi` |
| `resources.limits.cpu` | CPU limit for the Actual Budget pod | `500m` |
| `resources.limits.memory` | Memory limit for the Actual Budget pod | `512Mi` |
