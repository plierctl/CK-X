#!/bin/bash

# Validate that the Pods run, and that the namespace rules were not relaxed
SECURITY_LEVEL=$(kubectl get namespace edge -o jsonpath='{.metadata.labels.pod-security\.kubernetes\.io/enforce}' 2>/dev/null)

# Every Pod must run the new version and be available
TOTAL=$(kubectl get deployment gateway -n edge -o jsonpath='{.status.replicas}' 2>/dev/null)
UPDATED=$(kubectl get deployment gateway -n edge -o jsonpath='{.status.updatedReplicas}' 2>/dev/null)
AVAILABLE=$(kubectl get deployment gateway -n edge -o jsonpath='{.status.availableReplicas}' 2>/dev/null)

if [[ "$SECURITY_LEVEL" == "restricted" &&
      "$TOTAL" == "2" &&
      "$UPDATED" == "2" &&
      "$AVAILABLE" == "2" ]]; then
    exit 0
else
    echo "Deployment 'gateway' does not run under the original namespace rules."
    echo "Found enforced Pod Security level: $SECURITY_LEVEL (expected: restricted)"
    echo "Found Pods in total: $TOTAL (expected: 2)"
    echo "Found updated Pods: $UPDATED (expected: 2)"
    echo "Found available Pods: $AVAILABLE (expected: 2)"
    exit 1
fi
