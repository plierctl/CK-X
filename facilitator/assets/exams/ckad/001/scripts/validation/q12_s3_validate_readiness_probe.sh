#!/bin/bash

# Validate that the readiness probe opens a TCP connection to port 80 every 10 seconds

# A probe can use the name of port 80 instead of the number
PORT_80_NAME=$(kubectl get pod health-pod -n workloads -o jsonpath='{.spec.containers[0].ports[?(@.containerPort==80)].name}' 2>/dev/null)

# Get the image and the probe settings
IMAGE=$(kubectl get pod health-pod -n workloads -o jsonpath='{.spec.containers[0].image}' 2>/dev/null)
PROBE_PORT=$(kubectl get pod health-pod -n workloads -o jsonpath='{.spec.containers[0].readinessProbe.tcpSocket.port}' 2>/dev/null)
PROBE_PERIOD=$(kubectl get pod health-pod -n workloads -o jsonpath='{.spec.containers[0].readinessProbe.periodSeconds}' 2>/dev/null)

if [[ -z "$PROBE_PORT" ]]; then
    echo "The readiness probe does not use a TCP socket."
    exit 1
fi

if [[ ("$IMAGE" == "nginx" || "$IMAGE" == "nginx:latest") &&
      ("$PROBE_PORT" == "80" || "$PROBE_PORT" == "$PORT_80_NAME") &&
      "$PROBE_PERIOD" == "10" ]]; then
    exit 0
else
    echo "The readiness probe is not configured correctly."
    echo "Found image: $IMAGE (expected: nginx)"
    echo "Found port: $PROBE_PORT (expected: 80)"
    echo "Found periodSeconds: $PROBE_PERIOD (expected: 10)"
    exit 1
fi
