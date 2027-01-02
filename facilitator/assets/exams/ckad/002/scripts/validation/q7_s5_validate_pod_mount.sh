#!/bin/bash

# Validate that the PersistentVolumeClaim is mounted at /var/lib/mysql

# Find the volume that is mounted at /var/lib/mysql
VOLUME=$(kubectl get pod db-pod -n state -o jsonpath='{.spec.containers[0].volumeMounts[?(@.mountPath=="/var/lib/mysql")].name}' 2>/dev/null)

# Find out what this volume contains
SOURCE=$(kubectl get pod db-pod -n state -o jsonpath="{.spec.volumes[?(@.name==\"$VOLUME\")].persistentVolumeClaim.claimName}" 2>/dev/null)

if [[ "$SOURCE" == "db-pvc" ]]; then
    exit 0
else
    echo "Pod 'db-pod' does not mount the PersistentVolumeClaim at /var/lib/mysql."
    echo "Found PersistentVolumeClaim: $SOURCE (expected: db-pvc)"
    exit 1
fi
