#!/bin/bash
set -o pipefail
kubectl get pv pv-storage -o json | jq -e '.spec.hostPath.path == "/mnt/data" and .spec.storageClassName == "fast-storage"' >/dev/null || { echo "PV must use /mnt/data and fast-storage"; exit 1; }
