#!/bin/bash

# Validate that the container has no extra privileges
ESCALATION=$(kubectl get deployment gateway -n edge -o jsonpath='{.spec.template.spec.containers[0].securityContext.allowPrivilegeEscalation}' 2>/dev/null)
DROPPED=$(kubectl get deployment gateway -n edge -o jsonpath='{.spec.template.spec.containers[0].securityContext.capabilities.drop[*]}' 2>/dev/null)

if [[ "$ESCALATION" == "false" && "$DROPPED" == *"ALL"* ]]; then
    exit 0
else
    echo "The container still has extra privileges."
    echo "Found allowPrivilegeEscalation: $ESCALATION (expected: false)"
    echo "Found dropped capabilities: $DROPPED (expected: ALL)"
    exit 1
fi
