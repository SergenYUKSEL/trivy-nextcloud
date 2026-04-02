# trivy-nextcloud

Vulnerability scanning pipeline for the [Nextcloud](https://hub.docker.com/_/nextcloud) Docker Hub image using [Trivy](https://trivy.dev).

## Pipeline overview

| Trigger | What runs |
|---------|-----------|
| Push / PR to `main` | Full scan of `nextcloud:latest` |
| Every Monday 08:00 UTC | Scheduled scan of `nextcloud:latest` |
| Manual (`workflow_dispatch`) | Scan any tag, any severity level |

Results are published to **three places**:
1. **GitHub Security tab** (SARIF upload)
2. **Actions artifact** (JSON + SARIF, kept 30 days)
3. **Job logs** (human-readable table)

The job **fails** if any `CRITICAL` vulnerability is found.

## Local scan

### Prerequisites

```bash
# macOS
brew install trivy

# Linux (script)
curl -sfL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh | sh -s -- -b /usr/local/bin

# Docker (no install needed)
docker run --rm -v /var/run/docker.sock:/var/run/docker.sock aquasec/trivy image nextcloud:latest
```

### Run

```bash
# Scan nextcloud:latest (CRITICAL + HIGH)
./scan.sh

# Scan a specific tag
./scan.sh 30-apache

# Scan with custom severity levels
./scan.sh latest CRITICAL,HIGH,MEDIUM
```

Reports are saved to `./reports/trivy-<tag>.json`.

## Configuration

| File | Purpose |
|------|---------|
| `trivy.yaml` | Default Trivy options (scanners, severity, format) |
| `.trivyignore` | CVE IDs to suppress (with optional expiry date) |
| `.github/workflows/trivy-scan.yml` | GitHub Actions pipeline |

## Suppress a CVE

Add an entry to `.trivyignore`:

```
# CVE-YYYY-XXXXX YYYY-MM-DD Reason for suppression
CVE-2023-12345 2024-12-31 Accepted risk, patched at network layer
```

## Available Nextcloud tags

See https://hub.docker.com/_/nextcloud/tags for all available tags (e.g. `latest`, `30`, `30-apache`, `30-fpm`, `30-fpm-alpine`).
