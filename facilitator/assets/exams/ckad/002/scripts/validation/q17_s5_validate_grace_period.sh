#!/bin/bash

# Validate the termination grace period
GRACE_PERIOD=$(kubectl get pod lifecycle-pod -n pod-lifecycle -o jsonpath='{.spec.terminationGracePeriodSeconds}' 2>/dev/null)

if [[ "$GRACE_PERIOD" == "30" ]]; then
    exit 0
else
    echo "Pod 'lifecycle-pod' does not have the correct termination grace period."
    echo "Found terminationGracePeriodSeconds: $GRACE_PERIOD (expected: 30)"
    exit 1
fi
