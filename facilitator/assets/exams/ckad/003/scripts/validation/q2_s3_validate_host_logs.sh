#!/bin/bash

# Validate that the node's /var/log is mounted read-only at /host/log

# Find the volume that is mounted at /host/log
VOLUME=$(kubectl get daemonset node-agent -n fleet -o jsonpath='{.spec.template.spec.containers[0].volumeMounts[?(@.mountPath=="/host/log")].name}' 2>/dev/null)
READONLY=$(kubectl get daemonset node-agent -n fleet -o jsonpath='{.spec.template.spec.containers[0].volumeMounts[?(@.mountPath=="/host/log")].readOnly}' 2>/dev/null)

# Find the folder on the node that this volume uses
NODE_PATH=$(kubectl get daemonset node-agent -n fleet -o jsonpath="{.spec.template.spec.volumes[?(@.name==\"$VOLUME\")].hostPath.path}" 2>/dev/null)

if [[ ("$NODE_PATH" == "/var/log" || "$NODE_PATH" == "/var/log/") && "$READONLY" == "true" ]]; then
    exit 0
else
    echo "The log folder of the node is not mounted correctly."
    echo "Found folder on the node: $NODE_PATH (expected: /var/log)"
    echo "Found readOnly: $READONLY (expected: true)"
    exit 1
fi
