#!/bin/bash

# Validate that one agent is ready on every node
NODES=$(kubectl get nodes --no-headers 2>/dev/null | wc -l)
READY=$(kubectl get daemonset node-agent -n fleet -o jsonpath='{.status.numberReady}' 2>/dev/null)

if [[ -n "$READY" && "$READY" -eq "$NODES" ]]; then
    exit 0
else
    echo "The agent is not ready on every node."
    echo "Found ready Pods: $READY (expected: $NODES)"
    exit 1
fi
