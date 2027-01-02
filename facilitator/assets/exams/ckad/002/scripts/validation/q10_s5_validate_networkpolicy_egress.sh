#!/bin/bash

# Validate that the secure-db Pod (app=db) only allows egress to role=monitoring on TCP port 8080.
# NetworkPolicies add up, so look at the egress rules of every policy that applies to the Pod.
RULES=$(kubectl get networkpolicy -n networking -o json 2>/dev/null |
    jq '.items[].spec
        | select(.podSelector == {} or .podSelector.matchLabels == {"app": "db"})
        | select(.policyTypes | index("Egress"))
        | .egress[]?')

# List every allowed destination and port. Identical ones are shown once.
PEERS=$(echo "$RULES" | jq -c '.to[]?' | sort -u)
PORTS=$(echo "$RULES" | jq -cS '.ports[]?' | sort -u)

# A rule without "to" allows everyone, and a rule without "ports" allows every port
OPEN_RULES=$(echo "$RULES" | jq -c 'select(.to == null or .ports == null)')

if [[ "$PEERS" == '{"podSelector":{"matchLabels":{"role":"monitoring"}}}' &&
      "$PORTS" == '{"port":8080,"protocol":"TCP"}' &&
      "$OPEN_RULES" == "" ]]; then
    exit 0
else
    echo "The egress rules for the secure-db Pod are not correct."
    echo "Found allowed Pods: $PEERS (expected: only role=monitoring)"
    echo "Found allowed ports: $PORTS (expected: only TCP 8080)"
    echo "Found rules that allow too much: $OPEN_RULES (expected: none)"
    exit 1
fi
