#!/bin/bash

# Validate that the container is non-root and read-only, with no capabilities
NON_ROOT=$(kubectl get pod secure-app -n security -o jsonpath='{.spec.containers[0].securityContext.runAsNonRoot}' 2>/dev/null)
READONLY_ROOT=$(kubectl get pod secure-app -n security -o jsonpath='{.spec.containers[0].securityContext.readOnlyRootFilesystem}' 2>/dev/null)
DROPPED=$(kubectl get pod secure-app -n security -o jsonpath='{.spec.containers[0].securityContext.capabilities.drop[*]}' 2>/dev/null)
ADDED=$(kubectl get pod secure-app -n security -o jsonpath='{.spec.containers[0].securityContext.capabilities.add[*]}' 2>/dev/null)

if [[ "$NON_ROOT" == "true" &&
      "$READONLY_ROOT" == "true" &&
      "$DROPPED" == *"ALL"* &&
      "$ADDED" == "" ]]; then
    exit 0
else
    echo "The security context is not configured correctly."
    echo "Found runAsNonRoot: $NON_ROOT (expected: true)"
    echo "Found readOnlyRootFilesystem: $READONLY_ROOT (expected: true)"
    echo "Found dropped capabilities: $DROPPED (expected: ALL)"
    echo "Found added capabilities: $ADDED (expected: none)"
    exit 1
fi
