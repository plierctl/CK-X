#!/bin/bash

# Validate that the readiness probe sends HTTP GET / to port 80, starting after 5s, every 3s

# A probe can use the name of port 80 instead of the number
PORT_80_NAME=$(kubectl get pod probes-pod -n observability -o jsonpath='{.spec.containers[0].ports[?(@.containerPort==80)].name}' 2>/dev/null)

# Get the image and the probe settings
IMAGE=$(kubectl get pod probes-pod -n observability -o jsonpath='{.spec.containers[0].image}' 2>/dev/null)
PROBE_PATH=$(kubectl get pod probes-pod -n observability -o jsonpath='{.spec.containers[0].readinessProbe.httpGet.path}' 2>/dev/null)
PROBE_SCHEME=$(kubectl get pod probes-pod -n observability -o jsonpath='{.spec.containers[0].readinessProbe.httpGet.scheme}' 2>/dev/null)
PROBE_PORT=$(kubectl get pod probes-pod -n observability -o jsonpath='{.spec.containers[0].readinessProbe.httpGet.port}' 2>/dev/null)
PROBE_DELAY=$(kubectl get pod probes-pod -n observability -o jsonpath='{.spec.containers[0].readinessProbe.initialDelaySeconds}' 2>/dev/null)
PROBE_PERIOD=$(kubectl get pod probes-pod -n observability -o jsonpath='{.spec.containers[0].readinessProbe.periodSeconds}' 2>/dev/null)

if [[ ("$IMAGE" == "nginx" || "$IMAGE" == "nginx:latest") &&
      "$PROBE_PATH" == "/" &&
      "$PROBE_SCHEME" == "HTTP" &&
      ("$PROBE_PORT" == "80" || "$PROBE_PORT" == "$PORT_80_NAME") &&
      "$PROBE_DELAY" == "5" &&
      "$PROBE_PERIOD" == "3" ]]; then
    exit 0
else
    echo "The readiness probe is not configured correctly."
    echo "Found image: $IMAGE (expected: nginx)"
    echo "Found path: $PROBE_PATH (expected: /)"
    echo "Found scheme: $PROBE_SCHEME (expected: HTTP)"
    echo "Found port: $PROBE_PORT (expected: 80)"
    echo "Found initialDelaySeconds: $PROBE_DELAY (expected: 5)"
    echo "Found periodSeconds: $PROBE_PERIOD (expected: 3)"
    exit 1
fi
