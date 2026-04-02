#!/usr/bin/env bash
# Local Trivy scan script for nextcloud Docker Hub image
# Usage: ./scan.sh [TAG] [SEVERITY]
#   TAG      : Nextcloud image tag (default: latest)
#   SEVERITY : Comma-separated severity levels (default: CRITICAL,HIGH)
#
# Prerequisites: trivy must be installed
#   macOS  : brew install trivy
#   Linux  : https://trivy.dev/docs/latest/getting-started/installation/

set -euo pipefail

TAG="${1:-latest}"
SEVERITY="${2:-CRITICAL,HIGH}"
IMAGE="nextcloud:${TAG}"
REPORT_DIR="./reports"

echo "================================================"
echo " Trivy scan: ${IMAGE}"
echo " Severity  : ${SEVERITY}"
echo "================================================"

# Check trivy is available
if ! command -v trivy &>/dev/null; then
  echo "ERROR: trivy is not installed."
  echo "Install it with: brew install trivy"
  exit 1
fi

# Pull the image first so Trivy works in offline-cache mode afterwards
echo ""
echo "[1/3] Pulling image from Docker Hub..."
docker pull "${IMAGE}"

# Create report directory
mkdir -p "${REPORT_DIR}"

# Table output (human-readable)
echo ""
echo "[2/3] Scanning (table)..."
trivy image \
  --config trivy.yaml \
  --severity "${SEVERITY}" \
  --format table \
  "${IMAGE}"

# JSON report
echo ""
echo "[3/3] Generating JSON report → ${REPORT_DIR}/trivy-${TAG}.json"
trivy image \
  --config trivy.yaml \
  --severity "${SEVERITY}" \
  --format json \
  --output "${REPORT_DIR}/trivy-${TAG}.json" \
  "${IMAGE}"

echo ""
echo "Done. Full report saved to ${REPORT_DIR}/trivy-${TAG}.json"
