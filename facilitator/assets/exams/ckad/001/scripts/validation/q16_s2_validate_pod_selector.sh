#!/bin/bash

# Validate that the NetworkPolicy applies to Pods with the label app=web
SELECTOR=$(kubectl get networkpolicy allow-traffic -n networking -o jsonpath='{.spec.podSelector.matchLabels}' 2>/dev/null)

if [[ "$SELECTOR" == '{"app":"web"}' ]]; then
    exit 0
else
    echo "NetworkPolicy 'allow-traffic' does not apply to the correct Pods."
    echo "Found labels: $SELECTOR (expected: only app=web)"
    exit 1
fi
