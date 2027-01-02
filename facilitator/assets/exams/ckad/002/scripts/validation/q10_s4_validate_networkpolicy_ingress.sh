#!/bin/bash

# Validate that the secure-db Pod (app=db) only allows ingress from role=frontend on TCP port 5432.
# NetworkPolicies add up, so look at the ingress rules of every policy that applies to the Pod.
RULES=$(kubectl get networkpolicy -n networking -o json 2>/dev/null |
    jq '.items[].spec
        | select(.podSelector == {} or .podSelector.matchLabels == {"app": "db"})
        | select(.policyTypes | index("Ingress"))
        | .ingress[]?')

# List every allowed source and port. Identical ones are shown once.
PEERS=$(echo "$RULES" | jq -c '.from[]?' | sort -u)
PORTS=$(echo "$RULES" | jq -cS '.ports[]?' | sort -u)

# A rule without "from" allows everyone, and a rule without "ports" allows every port
OPEN_RULES=$(echo "$RULES" | jq -c 'select(.from == null or .ports == null)')

if [[ "$PEERS" == '{"podSelector":{"matchLabels":{"role":"frontend"}}}' &&
      "$PORTS" == '{"port":5432,"protocol":"TCP"}' &&
      "$OPEN_RULES" == "" ]]; then
    exit 0
else
    echo "The ingress rules for the secure-db Pod are not correct."
    echo "Found allowed Pods: $PEERS (expected: only role=frontend)"
    echo "Found allowed ports: $PORTS (expected: only TCP 5432)"
    echo "Found rules that allow too much: $OPEN_RULES (expected: none)"
    exit 1
fi
