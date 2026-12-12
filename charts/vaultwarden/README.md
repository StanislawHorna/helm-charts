# Vaultwarden

A Helm chart for deploying Vaultwarden, an unofficial Bitwarden-compatible server written in Rust, on a single-node k0s Kubernetes cluster. This chart configures Vaultwarden with persistent SQLite storage, HashiCorp Vault integration via External Secrets Operator, optional Authentik OAuth/OIDC SSO, SMTP email credentials, Traefik Gateway API routing, and custom self-signed Root CA trust injection.

## Key Features

- **Password Management Server**: Deploys `vaultwarden/server` listening on unprivileged port `8080` (`ROCKET_PORT=8080`) with startup, readiness, and liveness probes against `/alive`.
- **Single-Node Safe Persistence**: Uses `replicas: 1` and `Recreate` deployment strategy with a `ReadWriteOnce` PersistentVolumeClaim mounted at `/data` for SQLite database, attachments, and icons.
- **Gateway API Routing**: Leverages Traefik and Kubernetes Gateway API `HTTPRoute` resources with automatic HTTP-to-HTTPS redirection (`301`) and TLS termination on the Gateway (`websecure`). WebSockets are served natively on the main HTTP port.
- **Admin Panel & Vault Secret Generation**: Automatically generates and syncs `ADMIN_TOKEN` via `vault-initial-secrets-generator` and External Secrets Operator.
- **Authentik OAuth/OIDC Integration**: Optional automated generation and synchronization of OIDC credentials (`SSO_CLIENT_ID`, `SSO_CLIENT_SECRET`, `SSO_AUTHORITY`) with Vault and ESO, plus optional Web Vault UI SSO button text patching (`generateAuthentikOAuthSecrets.ssoButtonText`, Web Vault only).
- **SMTP Email Integration**: Optional ExternalSecret mapping Vault email credentials (`email_host`, `email_port`, `email`, `password`) to Vaultwarden's `SMTP_*` environment variables.
- **Combined Root CA Trust Injection**: When `selfSingedRootCA.enabled` is true, an initContainer merges the system CA bundle with the custom Root CA from Vault into `SSL_CERT_FILE`, preserving trust for both internal services (e.g., Authentik) and external services (e.g., SMTP).

## Getting Started

### Prerequisites

- A Kubernetes cluster (v1.24+, e.g., single-node k0s)
- Helm 3.x installed
- [External Secrets Operator](https://external-secrets.io/) and access to a HashiCorp Vault instance
- [Gateway API](https://gateway-api.sigs.k8s.io/) CRDs and Traefik (or another compatible Gateway provider) installed

### Installation

1. Clone this repository:

   ```bash
   git clone https://github.com/stanislawhorna/helm-charts.git
   cd helm-charts
   ```

2. Configure your options in `charts/vaultwarden/values.yaml` (or provide a custom values file such as `prod-values.yaml`).

3. Install the chart:
   ```bash
   helm upgrade --install vaultwarden ./charts/vaultwarden \
     --namespace vaultwarden \
     --create-namespace
   ```

### Post-Install & Authentik OIDC Notes

- **Disable Open Signups**: `vaultwarden.config.signupsAllowed` defaults to `true` for initial account creation. Once your accounts are created, set `vaultwarden.config.signupsAllowed: false` (and rely on invitations or SSO) and upgrade the release.
- **Authentik Redirect URI**: When configuring the OAuth2/OIDC Provider in Authentik for the `vaultwarden` slug, set the Redirect URI to:
  ```text
  https://<your-vaultwarden-domain>/identity/connect/oidc-signin
  ```
- **Email Verification Claim**: Vaultwarden requires `email_verified: true` in the OIDC claims if `ssoAllowUnknownEmailVerification` is `false`.

## Repository Structure

- `charts/vaultwarden/`: The primary chart directory.
  - `templates/`: Kubernetes manifests including deployment, service, configmap, PVC, external-secrets, secrets-job, and gateway routing.
  - `values.yaml`: Main configuration settings.
  - `prod-values.yaml`: Production environment override settings.

## Configuration

The following table highlights the core configuration parameters.

| Parameter | Description | Default |
| :--- | :--- | :--- |
| `vaultwarden.image.repository` | Vaultwarden container image repository | `vaultwarden/server` |
| `vaultwarden.image.tag` | Vaultwarden container image tag | `1.37.5` |
| `vaultwarden.config.signupsAllowed` | Allow new user registrations | `true` |
| `vaultwarden.config.invitationsAllowed` | Allow organization invitations | `true` |
| `vaultwarden.config.showPasswordHint` | Allow password hints on login screen | `false` |
| `vaultwarden.config.emergencyAccessAllowed` | Enable emergency access feature | `true` |
| `vaultwarden.config.sendsAllowed` | Enable Bitwarden Send | `true` |
| `vaultwarden.config.ipHeader` | Header used to detect client IP behind Traefik | `X-Real-IP` |
| `vaultwarden.adminPanel.enabled` | Generate and inject `ADMIN_TOKEN` for `/admin` | `true` |
| `vaultwarden.adminPanel.kvPrefix` | Vault KV path prefix for admin secrets | `vaultwarden` |
| `gateway.enabled` | Enable Kubernetes Gateway API `HTTPRoute` | `true` |
| `gateway.rootUrl` | Hostname/root URL for Vaultwarden (`DOMAIN`) | `https://vaultwarden.example.com` |
| `gateway.gatewayName` | Name of the parent Gateway | `traefik-gateway` |
| `gateway.gatewayNamespace` | Namespace of the parent Gateway | `traefik` |
| `gateway.allowHttp` | Allow unencrypted HTTP traffic (disables redirect) | `false` |
| `persistence.enabled` | Enable persistent storage for Vaultwarden `/data` | `true` |
| `persistence.data.size` | Size of the data volume | `10Gi` |
| `persistence.data.storageClassName` | Storage class name for the data volume | `local-path-static` |
| `emailCredentials.enabled` | Sync SMTP credentials from Vault via ESO | `false` |
| `emailCredentials.ClusterSecretStoreName` | ClusterSecretStore name for SMTP credentials | `hcp-vault-secret-store` |
| `emailCredentials.path` | Vault KV path for SMTP credentials | `path/to/email/credentials` |
| `emailCredentials.smtpSecurity` | SMTP security mode (`starttls`, `force_tls`, `off`) | `starttls` |
| `selfSingedRootCA.enabled` | Merge a custom self-signed Root CA into `SSL_CERT_FILE` | `true` |
| `selfSingedRootCA.ClusterSecretStoreName` | Name of the ClusterSecretStore for Root CA | `hcp-vault-secret-store` |
| `selfSingedRootCA.kvName` | Vault KV path for Root CA | `keyvault/self-signed-root-ca` |
| `selfSingedRootCA.certificateProperty` | Secret property containing the certificate | `certificate` |
| `generateAuthentikOAuthSecrets.enabled` | Enable OIDC SSO (`SSO_ENABLED`) and generate Authentik secrets | `false` |
| `generateAuthentikOAuthSecrets.authentikHost` | Base URL of the Authentik instance | `https://authentik.example.com` |
| `generateAuthentikOAuthSecrets.kvPrefix` | Vault KV path prefix for Authentik OAuth secrets | `authentik` |
| `generateAuthentikOAuthSecrets.ssoButtonText` | Custom Web Vault UI label for the SSO login button (Web Vault only) | `""` |
| `secretsGenerator.kvName` | Target Vault KV name for generated secrets | `k8s` |
| `secretsGenerator.ClusterSecretStoreName` | ClusterSecretStore name for generated secrets | `hcp-vault-secret-store` |
| `resources.requests.cpu` | CPU request for the Vaultwarden pod | `50m` |
| `resources.requests.memory` | Memory request for the Vaultwarden pod | `128Mi` |
| `resources.limits.cpu` | CPU limit for the Vaultwarden pod | `500m` |
| `resources.limits.memory` | Memory limit for the Vaultwarden pod | `512Mi` |
