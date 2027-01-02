#!/bin/bash

# Validate that all replicas run within the original quota

# The quota must not be changed
QUOTA_CPU=$(kubectl get resourcequota team-quota -n sandbox-team -o jsonpath='{.spec.hard.requests\.cpu}' 2>/dev/null)
QUOTA_MEMORY=$(kubectl get resourcequota team-quota -n sandbox-team -o jsonpath='{.spec.hard.requests\.memory}' 2>/dev/null)

# Every Pod must run the new version and be available
TOTAL=$(kubectl get deployment render -n sandbox-team -o jsonpath='{.status.replicas}' 2>/dev/null)
UPDATED=$(kubectl get deployment render -n sandbox-team -o jsonpath='{.status.updatedReplicas}' 2>/dev/null)
AVAILABLE=$(kubectl get deployment render -n sandbox-team -o jsonpath='{.status.availableReplicas}' 2>/dev/null)

if [[ "$QUOTA_CPU" == "400m" &&
      "$QUOTA_MEMORY" == "512Mi" &&
      "$TOTAL" == "3" &&
      "$UPDATED" == "3" &&
      "$AVAILABLE" == "3" ]]; then
    exit 0
else
    echo "Deployment 'render' does not run within the original quota."
    echo "Found quota for CPU requests: $QUOTA_CPU (expected: 400m)"
    echo "Found quota for memory requests: $QUOTA_MEMORY (expected: 512Mi)"
    echo "Found Pods in total: $TOTAL (expected: 3)"
    echo "Found updated Pods: $UPDATED (expected: 3)"
    echo "Found available Pods: $AVAILABLE (expected: 3)"
    exit 1
fi
