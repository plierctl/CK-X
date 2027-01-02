#!/bin/bash

# Validate that one volume at /etc/report combines the Secret and the ConfigMap

# Find the volume that is mounted at /etc/report
VOLUME=$(kubectl get pod reporter -n reports -o jsonpath='{.spec.containers[0].volumeMounts[?(@.mountPath=="/etc/report")].name}' 2>/dev/null)

# Get the sources of this volume
SECRET=$(kubectl get pod reporter -n reports -o jsonpath="{.spec.volumes[?(@.name==\"$VOLUME\")].projected.sources[*].secret.name}" 2>/dev/null)
CONFIGMAP=$(kubectl get pod reporter -n reports -o jsonpath="{.spec.volumes[?(@.name==\"$VOLUME\")].projected.sources[*].configMap.name}" 2>/dev/null)

# Kubernetes shows file modes as decimal numbers: 0400 is 256
MODE=$(kubectl get pod reporter -n reports -o jsonpath="{.spec.volumes[?(@.name==\"$VOLUME\")].projected.defaultMode}" 2>/dev/null)

if [[ "$SECRET" == "api-token" && "$CONFIGMAP" == "report-settings" && "$MODE" == "256" ]]; then
    exit 0
else
    echo "The volume at /etc/report is not correct."
    echo "Found Secret: $SECRET (expected: api-token)"
    echo "Found ConfigMap: $CONFIGMAP (expected: report-settings)"
    echo "Found default mode: $MODE (expected: 256, which is 0400)"
    exit 1
fi
