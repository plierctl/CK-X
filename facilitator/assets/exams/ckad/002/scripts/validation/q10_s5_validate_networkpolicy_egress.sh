#!/bin/bash

# Validate that the only allowed egress is to role=monitoring on TCP port 8080.
# NetworkPolicies add up, so this reads the egress rules of all policies in the namespace.
# Comparing the whole list of rules makes sure that nothing else is allowed.
EXPECTED='[{"ports":[{"port":8080,"protocol":"TCP"}],"to":[{"podSelector":{"matchLabels":{"role":"monitoring"}}}]}]'
EGRESS=$(kubectl get networkpolicy -n networking -o jsonpath='{.items[*].spec.egress}' 2>/dev/null)

# One of the policies must apply to the secure-db Pod (app=db), and the policies must restrict egress
POLICIES=$(kubectl get networkpolicy -n networking -o jsonpath='{.items[?(@.spec.podSelector.matchLabels.app=="db")].metadata.name}' 2>/dev/null)
TYPES=$(kubectl get networkpolicy -n networking -o jsonpath='{.items[*].spec.policyTypes[*]}' 2>/dev/null)

if [[ "$EGRESS" == "$EXPECTED" && "$POLICIES" != "" && "$TYPES" == *"Egress"* ]]; then
    exit 0
else
    echo "The egress rules for the secure-db Pod are not correct."
    echo "Found:    $EGRESS"
    echo "Expected: $EXPECTED"
    echo "Found policies for app=db: $POLICIES (expected: at least one)"
    echo "Found policy types: $TYPES (should include Egress)"
    exit 1
fi
