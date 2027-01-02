#!/bin/bash

# Validate that traffic can flow, and that the NetworkPolicies were not changed

# Get the labels of the Pods
FRONTEND_ROLE=$(kubectl get pod frontend -n clinic -o jsonpath='{.metadata.labels.role}' 2>/dev/null)
API_ROLE=$(kubectl get pod api -n clinic -o jsonpath='{.metadata.labels.role}' 2>/dev/null)
DB_ROLE=$(kubectl get pod db -n clinic -o jsonpath='{.metadata.labels.role}' 2>/dev/null)

# Get the NetworkPolicies and who they allow
POLICIES=$(kubectl get networkpolicy -n clinic -o jsonpath='{.items[*].metadata.name}' 2>/dev/null)
API_TARGET=$(kubectl get networkpolicy allow-to-api -n clinic -o jsonpath='{.spec.podSelector.matchLabels.role}' 2>/dev/null)
API_SOURCE=$(kubectl get networkpolicy allow-to-api -n clinic -o jsonpath='{.spec.ingress[*].from[*].podSelector.matchLabels.role}' 2>/dev/null)
DB_TARGET=$(kubectl get networkpolicy allow-to-db -n clinic -o jsonpath='{.spec.podSelector.matchLabels.role}' 2>/dev/null)
DB_SOURCE=$(kubectl get networkpolicy allow-to-db -n clinic -o jsonpath='{.spec.ingress[*].from[*].podSelector.matchLabels.role}' 2>/dev/null)

if [[ "$FRONTEND_ROLE" == "frontend" &&
      "$API_ROLE" == "api" &&
      "$DB_ROLE" == "db" &&
      "$POLICIES" == "allow-to-api allow-to-db deny-all" &&
      "$API_TARGET" == "api" &&
      "$API_SOURCE" == "frontend" &&
      "$DB_TARGET" == "db" &&
      "$DB_SOURCE" == "api" ]]; then
    exit 0
else
    echo "The Pods or the NetworkPolicies are not correct."
    echo "Found role of Pod frontend: $FRONTEND_ROLE (expected: frontend)"
    echo "Found role of Pod api: $API_ROLE (expected: api)"
    echo "Found role of Pod db: $DB_ROLE (expected: db)"
    echo "Found NetworkPolicies: $POLICIES (expected: allow-to-api allow-to-db deny-all)"
    echo "Found Pod protected by allow-to-api: $API_TARGET (expected: api)"
    echo "Found Pod allowed by allow-to-api: $API_SOURCE (expected: frontend)"
    echo "Found Pod protected by allow-to-db: $DB_TARGET (expected: db)"
    echo "Found Pod allowed by allow-to-db: $DB_SOURCE (expected: api)"
    exit 1
fi
