#!/bin/bash

# Validate the API group, kind and version of the CRD
GROUP=$(kubectl get crd backups.data.example.com -o jsonpath='{.spec.group}' 2>/dev/null)
KIND=$(kubectl get crd backups.data.example.com -o jsonpath='{.spec.names.kind}' 2>/dev/null)
SERVED=$(kubectl get crd backups.data.example.com -o jsonpath='{.spec.versions[?(@.name=="v1alpha1")].served}' 2>/dev/null)

if [[ "$GROUP" == "data.example.com" &&
      "$KIND" == "Backup" &&
      "$SERVED" == "true" ]]; then
    exit 0
else
    echo "CRD 'backups.data.example.com' is not correct."
    echo "Found group: $GROUP (expected: data.example.com)"
    echo "Found kind: $KIND (expected: Backup)"
    echo "Found v1alpha1 served: $SERVED (expected: true)"
    exit 1
fi
