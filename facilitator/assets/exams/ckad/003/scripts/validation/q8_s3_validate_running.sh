#!/bin/bash

# Validate that notifier runs, and that its start command was not changed
COMMAND=$(kubectl get deployment notifier -n alerts -o jsonpath='{.spec.template.spec.containers[0].command[*]}' 2>/dev/null)

if [[ "$COMMAND" != *"SMTP_HOST is not set"* ]]; then
    echo "The start command was changed."
    exit 1
fi

# The new Pod must be available, and the old one must be gone
TOTAL=$(kubectl get deployment notifier -n alerts -o jsonpath='{.status.replicas}' 2>/dev/null)
UPDATED=$(kubectl get deployment notifier -n alerts -o jsonpath='{.status.updatedReplicas}' 2>/dev/null)
AVAILABLE=$(kubectl get deployment notifier -n alerts -o jsonpath='{.status.availableReplicas}' 2>/dev/null)

if [[ "$TOTAL" == "1" && "$UPDATED" == "1" && "$AVAILABLE" == "1" ]]; then
    exit 0
else
    echo "Deployment 'notifier' is not running."
    echo "Found Pods in total: $TOTAL (expected: 1)"
    echo "Found updated Pods: $UPDATED (expected: 1)"
    echo "Found available Pods: $AVAILABLE (expected: 1)"
    exit 1
fi
