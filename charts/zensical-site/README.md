# Zensical Site

A Helm chart that clones, builds and serves a static site with [Zensical](https://zensical.org/) on Kubernetes, without a custom container image.

On every pod start:

1. **`git-sync`** (init, `--one-time`) shallow-clones the docs repository into an `emptyDir`.
2. **`build-site`** (init, `ghcr.io/astral-sh/uv`) copies the sources to a writable workdir, overrides `site_url`, then runs `uv sync --frozen` → `scripts/build_diagrams.py --force` → `zensical build --strict --clean` and copies `site/` to a shared `emptyDir`.
3. **`nginx`** (`nginxinc/nginx-unprivileged`, port `8080`) serves the static site read-only.

## Key Features

- **No image to build or host**: uses upstream `git-sync`, `uv` and `nginx` images only.
- **Same build as CI**: `uv sync --frozen` against `uv.lock` and `--strict` Zensical build (a broken build keeps the old pod running during a rollout).
- **Internal `site_url`**: `site_url` in `zensical.toml` is rewritten to `gateway.rootUrl` (or `builder.siteUrl`).
- **Gateway API Routing**: Traefik `HTTPRoute`s with HTTP→HTTPS redirect.
- **Root CA Trust Injection**: Vault Root CA via External Secrets Operator so `git-sync` can clone from internal Forgejo.

## Prerequisites

- Kubernetes cluster with Gateway API CRDs and Traefik
- External Secrets Operator (if `selfSingedRootCA.enabled`)
- **Outbound internet access from the pod** during startup (PyPI for `uv sync`, plus anything the Zensical `social` plugin downloads). Set `builder.extraEnv` with `UV_INDEX_URL` to use a mirror.

## Updating the Site

`git-sync` runs once at startup, so new commits are picked up on the next pod start:

```bash
kubectl rollout restart deployment/zensical-site -n zensical-site
```

## Installation

```bash
helm upgrade --install zensical-site ./charts/zensical-site \
  -f ./charts/zensical-site/prod-values.yaml \
  --namespace zensical-site \
  --create-namespace
```

## Configuration

| Parameter | Description | Default |
| :--- | :--- | :--- |
| `nginxImage.repository` | nginx image | `nginxinc/nginx-unprivileged` |
| `nginxImage.tag` | nginx image tag | `1.27-alpine` |
| `gitSyncImage.repository` | git-sync image | `k8s.gcr.io/git-sync/git-sync` |
| `gitSyncImage.tag` | git-sync image tag | `v3.6.3` |
| `gitSync.gitRepo` | Site source repository URL | `https://github.com/your-username/zensical-site.git` |
| `gitSync.gitBranch` | Branch to build | `main` |
| `builder.image.repository` | Build image (uv + Python) | `ghcr.io/astral-sh/uv` |
| `builder.image.tag` | Build image tag | `python3.12-bookworm-slim` |
| `builder.strict` | Run `zensical build --strict` | `true` |
| `builder.siteUrl` | Override `site_url` (defaults to `gateway.rootUrl` + `/`) | `""` |
| `builder.extraEnv` | Extra env for the build (e.g. `UV_INDEX_URL`) | `[]` |
| `builder.resources` | Build init container resources | `200m/512Mi` → `1/1Gi` |
| `resources` | nginx container resources | `10m/32Mi` → `200m/128Mi` |
| `gateway.enabled` | Create `HTTPRoute`s | `true` |
| `gateway.rootUrl` | Public URL of the site | `https://site.example.com` |
| `gateway.gatewayName` | Parent Gateway name | `traefik-gateway` |
| `gateway.gatewayNamespace` | Parent Gateway namespace | `traefik` |
| `gateway.allowHttp` | Serve plain HTTP instead of redirecting | `false` |
| `selfSingedRootCA.enabled` | Trust Vault Root CA for `git-sync` | `true` |
| `selfSingedRootCA.ClusterSecretStoreName` | ClusterSecretStore for Root CA | `hcp-vault-secret-store` |
| `selfSingedRootCA.kvName` | Vault KV path for Root CA | `keyvault/self-signed-root-ca` |
| `selfSingedRootCA.certificateProperty` | Property holding the certificate | `certificate` |
