#!/bin/bash

# Validate that a DaemonSet runs the agent
IMAGE=$(kubectl get daemonset node-agent -n fleet -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)

if [[ "$IMAGE" == "busybox:1.36" ]]; then
    exit 0
else
    echo "DaemonSet 'node-agent' is missing or not correct."
    echo "Found image: $IMAGE (expected: busybox:1.36)"
    exit 1
fi
