#!/bin/bash

# Validate that the only allowed ingress is from tier=frontend on TCP port 80.
# Comparing the whole list of rules makes sure that nothing else is allowed.
EXPECTED='[{"from":[{"podSelector":{"matchLabels":{"tier":"frontend"}}}],"ports":[{"port":80,"protocol":"TCP"}]}]'
INGRESS=$(kubectl get networkpolicy allow-traffic -n networking -o jsonpath='{.spec.ingress}' 2>/dev/null)

if [[ "$INGRESS" == "$EXPECTED" ]]; then
    exit 0
else
    echo "NetworkPolicy 'allow-traffic' does not have the correct ingress rules."
    echo "Found:    $INGRESS"
    echo "Expected: $EXPECTED"
    exit 1
fi
