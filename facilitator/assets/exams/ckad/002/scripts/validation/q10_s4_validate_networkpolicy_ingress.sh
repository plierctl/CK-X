#!/bin/bash

# Validate that the only allowed ingress is from role=frontend on TCP port 5432.
# NetworkPolicies add up, so this reads the ingress rules of all policies in the namespace.
# Comparing the whole list of rules makes sure that nothing else is allowed.
EXPECTED='[{"from":[{"podSelector":{"matchLabels":{"role":"frontend"}}}],"ports":[{"port":5432,"protocol":"TCP"}]}]'
INGRESS=$(kubectl get networkpolicy -n networking -o jsonpath='{.items[*].spec.ingress}' 2>/dev/null)

# One of the policies must apply to the secure-db Pod (app=db), and the policies must restrict ingress
POLICIES=$(kubectl get networkpolicy -n networking -o jsonpath='{.items[?(@.spec.podSelector.matchLabels.app=="db")].metadata.name}' 2>/dev/null)
TYPES=$(kubectl get networkpolicy -n networking -o jsonpath='{.items[*].spec.policyTypes[*]}' 2>/dev/null)

if [[ "$INGRESS" == "$EXPECTED" && "$POLICIES" != "" && "$TYPES" == *"Ingress"* ]]; then
    exit 0
else
    echo "The ingress rules for the secure-db Pod are not correct."
    echo "Found:    $INGRESS"
    echo "Expected: $EXPECTED"
    echo "Found policies for app=db: $POLICIES (expected: at least one)"
    echo "Found policy types: $TYPES (should include Ingress)"
    exit 1
fi
