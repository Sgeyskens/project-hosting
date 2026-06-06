#!/bin/bash

set -euo pipefail

logfile="/var/log/trivy_image_vulnerability_scan.log"
config_logdir="/var/log/trivy_config_scans"
manifest_directory="/root/kubernetes/"
k8s_scan_output="/var/log/full-k8s-scan-report.json"

mkdir -p "$config_logdir"

echo "🔍 Extracting all unique container and initContainer images..."
images=$(kubectl get pods --all-namespaces -o jsonpath="{.items[*].spec['initContainers','containers'][*].image}" | tr -s '[:space:]' '\n' | sort -u)

echo "✅ Found images:"
echo "$images"
echo

# Scan each image
echo "🚀 Starting image vulnerability scans..."
for image in $images; do
  echo "🔎 Scanning image: $image"
  trivy image "$image" | tee -a "$logfile"
  echo "-----------------------------------"
done

# Cluster scan
echo "📦 Running full cluster scan..."
trivy k8s --report summary > "$k8s_scan_output"
echo "✅ Cluster scan saved to: $k8s_scan_output"

# Config scan
echo "🧾 Scanning configuration files in: $manifest_directory"
find "$manifest_directory" -type f \( -name "*.yml" -o -name "*.yaml" \) | while read -r file; do
  echo "📄 Processing file: $file"
  
  # Sanitize filename for log output
  filename=$(basename "$file")
  log_output="$config_logdir/${filename}.log"

  trivy config "$file" > "$log_output"
  echo "📝 Output saved to: $log_output"
  echo "-----------------------------------"
done

echo "✅ All scans completed."
