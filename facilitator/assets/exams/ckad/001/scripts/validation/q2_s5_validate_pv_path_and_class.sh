#!/bin/bash
# Expected hostPath /mnt/data and storageClassName fast-storage
resource=$(kubectl get pv pv-storage -o json) || exit 1

if ! jq -e '
    .spec.hostPath.path == "/mnt/data" and
    .spec.storageClassName == "fast-storage"
' <<< "$resource" >/dev/null; then
    echo "Expected hostPath /mnt/data and storageClassName fast-storage"
    jq -c '{hostPath: .spec.hostPath, storageClassName: .spec.storageClassName}' <<< "$resource" >&2
    exit 1
fi
