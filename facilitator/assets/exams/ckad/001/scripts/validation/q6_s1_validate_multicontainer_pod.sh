#!/bin/bash

# Validate that the Pod has the containers nginx and sidecar with the correct images
NGINX_IMAGE=$(kubectl get pod sidecar-pod -n troubleshooting -o jsonpath='{.spec.containers[?(@.name=="nginx")].image}' 2>/dev/null)

# The sidecar can be a normal container, or an init container that keeps running (restartPolicy: Always)
RESTART_POLICY=$(kubectl get pod sidecar-pod -n troubleshooting -o jsonpath='{.spec.initContainers[?(@.name=="sidecar")].restartPolicy}' 2>/dev/null)
if [[ "$RESTART_POLICY" == "Always" ]]; then
    SIDECAR_LIST="initContainers"
else
    SIDECAR_LIST="containers"
fi

SIDECAR_IMAGE=$(kubectl get pod sidecar-pod -n troubleshooting -o jsonpath="{.spec.${SIDECAR_LIST}[?(@.name==\"sidecar\")].image}" 2>/dev/null)

if [[ ("$NGINX_IMAGE" == "nginx" || "$NGINX_IMAGE" == "nginx:latest") &&
      ("$SIDECAR_IMAGE" == "busybox" || "$SIDECAR_IMAGE" == "busybox:latest") ]]; then
    exit 0
else
    echo "Pod 'sidecar-pod' does not have the correct containers."
    echo "Found image of container nginx: $NGINX_IMAGE (expected: nginx)"
    echo "Found image of container sidecar: $SIDECAR_IMAGE (expected: busybox)"
    exit 1
fi
