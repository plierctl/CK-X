#!/bin/bash

# Validate the hostPath and StorageClass of the PersistentVolume
HOST_PATH=$(kubectl get pv pv-storage -o jsonpath='{.spec.hostPath.path}' 2>/dev/null)
STORAGE_CLASS=$(kubectl get pv pv-storage -o jsonpath='{.spec.storageClassName}' 2>/dev/null)

if [[ "$HOST_PATH" == "/mnt/data" &&
      "$STORAGE_CLASS" == "fast-storage" ]]; then
    exit 0
else
    echo "PersistentVolume 'pv-storage' is not configured correctly."
    echo "Found hostPath: $HOST_PATH (expected: /mnt/data)"
    echo "Found storageClassName: $STORAGE_CLASS (expected: fast-storage)"
    exit 1
fi
