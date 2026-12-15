# ☸️ Helm Charts

[![Release Charts](https://github.com/StanislawHorna/helm-charts/actions/workflows/release.yaml/badge.svg)](https://github.com/StanislawHorna/helm-charts/actions/workflows/release.yaml)

A collection of curated Helm charts for deploying high-performance stacks on Kubernetes, with a focus on efficiency, observability, and modern cloud-native standards.

---

## 🚀 Available Charts

Explore our collection of production-ready charts.

| Chart                                                             | Description                                                                                                                                                                    | Links                                                                                                |
| :---------------------------------------------------------------- | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :--------------------------------------------------------------------------------------------------- |
| **[`lgtm-stack-single-node`](./charts/lgtm-stack-single-node)**   | The complete **LGTM Stack** (Loki, Grafana, Tempo, Mimir) + Alloy. Optimized for resource-constrained environments like single-node clusters or edge setups.                   | [Details](./charts/lgtm-stack-single-node) • [Values](./charts/lgtm-stack-single-node/values.yaml)   |
| **[`traefik-api-gateway`](./charts/traefik-api-gateway)**         | Modern **Traefik API Gateway** implementation leveraging the **Kubernetes Gateway API**. Includes automated TLS management with cert-manager.                                  | [Details](./charts/traefik-api-gateway) • [Values](./charts/traefik-api-gateway/values.yaml)         |
| **[`vault-integration`](./charts/vault-integration)**             | Integrating **HashiCorp Vault** with Kubernetes, providing automated certificate management via **cert-manager** and secret synchronization via **External Secrets Operator**. | [Details](./charts/vault-integration) • [Values](./charts/vault-integration/values.yaml)             |
| **[`storage-classes`](./charts/storage-classes)**                 | **Local Path Provisioner** for fast node-local storage and the **NFS CSI Driver** for shared network storage.                                                                  | [Details](./charts/storage-classes) • [Values](./charts/storage-classes/values.yaml)                 |
| **[`rust-fs`](./charts/rust-fs/)**                                | **rust-FS**, a lightweight and high-performance S3 compatible file storage application.                                                                                        | [Details](./charts/rust-fs/) • [Values](./charts/rust-fs/values.yaml)                                |
| **[`forgejo`](./charts/forgejo)**                                 | Self-hosted Git service **Forgejo** on Kubernetes. Includes a CloudNativePG PostgreSQL database, integrated Actions Runner, and HashiCorp Vault credential integration.        | [Details](./charts/forgejo) • [Values](./charts/forgejo/values.yaml)                                 |
| **[`authentik`](./charts/authentik)**                             | **authentik**, an open-source Identity Provider. Features modern SSO, user management, a CNPG PostgreSQL database, and automated secrets injection via Vault.                  | [Details](./charts/authentik) • [Values](./charts/authentik/values.yaml)                             |
| **[`outline`](./charts/outline)**                                 | Collaborative wiki and knowledge base **Outline** on Kubernetes. Includes a CNPG PostgreSQL database, local Redis cache, S3 storage integration, and Vault credential sync.    | [Details](./charts/outline) • [Values](./charts/outline/values.yaml)                                 |
| **[`argo-cd`](./charts/argo-cd)**                                 | Minimal custom Helm chart for **Argo CD**. Supports multi-cluster management, Gateway API routing, and Vault credential integration.                                           | [Details](./charts/argo-cd) • [Values](./charts/argo-cd/values.yaml)                                 |
| **[`netbox`](./charts/netbox)**                                   | Infrastructure resource modeling (IRM) application **NetBox** on Kubernetes. Includes integrated Redis cache, PostgreSQL support, and Vault credential integration.            | [Details](./charts/netbox) • [Values](./charts/netbox/values.yaml)                                   |
| **[`trek`](./charts/trek)**                                       | Real-time collaborative travel planner — with maps, budgets, packing lists, a journal                                                                                          | [Details](./charts/trek) • [Values](./charts/trek/values.yaml)                                       |
| **[`immich`](./charts/immich)**                                   | High performance self-hosted photo and video backup solution **Immich**. Includes PostgreSQL (S3 backup), Redis, machine learning, and external NFS library support.           | [Details](./charts/immich) • [Values](./charts/immich/values.yaml)                                   |
| **[`vikunja`](./charts/vikunja)**                                 | Self-hosted, open-source task management application **Vikunja**. Features Vault integration, Authentik OAuth/OIDC, and Traefik Gateway routing.                               | [Details](./charts/vikunja) • [Values](./charts/vikunja/values.yaml)                                 |
| **[`gatus`](./charts/gatus)**                                     | Automated service health dashboard **Gatus**. Features GitOps endpoint synchronization via `git-sync`, Slack alerting, Gateway API routing, and Vault Root CA injection. | [Details](./charts/gatus) • [Values](./charts/gatus/values.yaml)                                     |
| **[`homepage`](./charts/homepage)**                               | Customizable service dashboard **Homepage**. Features GitOps multi-file config sync & `yq` merge, Vault widget secrets & Root CA injection, Kubernetes/Gateway API integration, and Traefik Gateway routing. | [Details](./charts/homepage) • [Values](./charts/homepage/values.yaml)                               |
| **[`zensical-site`](./charts/zensical-site)**                     | Static site built with **Zensical** via `git-sync` + `uv` init containers and served by unprivileged `nginx` behind Traefik Gateway API.                                                                       | [Details](./charts/zensical-site) • [Values](./charts/zensical-site/values.yaml)                     |
| **[`actual-budget`](./charts/actual-budget)**                     | Privacy-focused personal finance app **Actual Budget**. Includes persistent storage, Vault/Authentik OIDC integration, Gateway API routing, and Root CA trust injection.       | [Details](./charts/actual-budget) • [Values](./charts/actual-budget/values.yaml)                     |
| **[`vaultwarden`](./charts/vaultwarden)**                         | Self-hosted Bitwarden-compatible password manager **Vaultwarden** for single-node clusters. Features SQLite persistence, Vault/ESO secret sync, Authentik OIDC, and Traefik Gateway routing. | [Details](./charts/vaultwarden) • [Values](./charts/vaultwarden/values.yaml)                         |
| **[`omada-exporter`](./charts/omada-exporter)**                   | Prometheus exporter for **TP-Link Omada Controller**. Integrates with Grafana Loki for logs and External Secrets Operator for credentials.                                     | [Details](./charts/omada-exporter) • [Values](./charts/omada-exporter/values.yaml)                   |
| **[`pve-exporter`](./charts/pve-exporter)**                       | Prometheus exporter for **Proxmox VE**. Supports multi-server environments and automated credential retrieval via External Secrets Operator.                                   | [Details](./charts/pve-exporter) • [Values](./charts/pve-exporter/values.yaml)                       |
| **[`synology-exporter`](./charts/synology-exporter)**             | Prometheus exporter for **Synology NAS** devices leveraging SNMP v3. Supports multiple devices and automated credential retrieval via External Secrets Operator.               | [Details](./charts/synology-exporter) • [Values](./charts/synology-exporter/values.yaml)             |
| **[`external-metrics-scrape`](./charts/external-metrics-scrape)** | A Helm chart for scraping external metrics from non-Kubernetes targets using Prometheus Operator's `ServiceMonitor` and `EndpointSlice` resources.                             | [Details](./charts/external-metrics-scrape) • [Values](./charts/external-metrics-scrape/values.yaml) |

---

## 🛠️ Getting Started

### 1. Add Repository

To start using these charts, add the repository to Helm:

```bash
helm repo add sh-helm-charts https://StanislawHorna.github.io/helm-charts
helm repo update
```

### 2. Install a Chart

Install any chart from the repository using the following command:

```bash
# Example: Installing the LGTM Stack
helm install my-lgtm sh-helm-charts/lgtm-stack-single-node --namespace observability --create-namespace
```

---

## 🧩 Key Features

- **Efficiency First**: Optimized configurations for minimal resource overhead.
- **Observability Built-in**: Deep integration with Grafana and Prometheus-compatible metrics.
- **Modern Standards**: Support for Kubernetes Gateway API and cloud-native practices.
- **Automated CI/CD**: Charts are linted and released automatically via GitHub Actions.
