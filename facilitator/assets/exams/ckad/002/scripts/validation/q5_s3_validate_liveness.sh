#!/bin/bash

# Validate that the liveness probe sends HTTP GET / to port 80, starting after 10s, every 5s

# A probe can use the name of port 80 instead of the number
PORT_80_NAME=$(kubectl get pod probes-pod -n observability -o jsonpath='{.spec.containers[0].ports[?(@.containerPort==80)].name}' 2>/dev/null)

# Get the image and the probe settings
IMAGE=$(kubectl get pod probes-pod -n observability -o jsonpath='{.spec.containers[0].image}' 2>/dev/null)
PROBE_PATH=$(kubectl get pod probes-pod -n observability -o jsonpath='{.spec.containers[0].livenessProbe.httpGet.path}' 2>/dev/null)
PROBE_SCHEME=$(kubectl get pod probes-pod -n observability -o jsonpath='{.spec.containers[0].livenessProbe.httpGet.scheme}' 2>/dev/null)
PROBE_PORT=$(kubectl get pod probes-pod -n observability -o jsonpath='{.spec.containers[0].livenessProbe.httpGet.port}' 2>/dev/null)
PROBE_DELAY=$(kubectl get pod probes-pod -n observability -o jsonpath='{.spec.containers[0].livenessProbe.initialDelaySeconds}' 2>/dev/null)
PROBE_PERIOD=$(kubectl get pod probes-pod -n observability -o jsonpath='{.spec.containers[0].livenessProbe.periodSeconds}' 2>/dev/null)

if [[ ("$IMAGE" == "nginx" || "$IMAGE" == "nginx:latest") &&
      "$PROBE_PATH" == "/" &&
      "$PROBE_SCHEME" == "HTTP" &&
      ("$PROBE_PORT" == "80" || "$PROBE_PORT" == "$PORT_80_NAME") &&
      "$PROBE_DELAY" == "10" &&
      "$PROBE_PERIOD" == "5" ]]; then
    exit 0
else
    echo "The liveness probe is not configured correctly."
    echo "Found image: $IMAGE (expected: nginx)"
    echo "Found path: $PROBE_PATH (expected: /)"
    echo "Found scheme: $PROBE_SCHEME (expected: HTTP)"
    echo "Found port: $PROBE_PORT (expected: 80)"
    echo "Found initialDelaySeconds: $PROBE_DELAY (expected: 10)"
    echo "Found periodSeconds: $PROBE_PERIOD (expected: 5)"
    exit 1
fi
