#!/bin/bash

# Validate that both containers mount log-volume at /var/my-log, and that the sidecar writes the date to it

# The sidecar can be a normal container, or an init container that keeps running (restartPolicy: Always)
RESTART_POLICY=$(kubectl get pod sidecar-pod -n troubleshooting -o jsonpath='{.spec.initContainers[?(@.name=="sidecar")].restartPolicy}' 2>/dev/null)
if [[ "$RESTART_POLICY" == "Always" ]]; then
    SIDECAR_LIST="initContainers"
else
    SIDECAR_LIST="containers"
fi

# Get the name of the volume that each container mounts at /var/my-log
NGINX_VOLUME=$(kubectl get pod sidecar-pod -n troubleshooting -o jsonpath='{.spec.containers[?(@.name=="nginx")].volumeMounts[?(@.mountPath=="/var/my-log")].name}' 2>/dev/null)
SIDECAR_VOLUME=$(kubectl get pod sidecar-pod -n troubleshooting -o jsonpath="{.spec.${SIDECAR_LIST}[?(@.name==\"sidecar\")].volumeMounts[?(@.mountPath==\"/var/my-log\")].name}" 2>/dev/null)

# The command can be written in command or in args
COMMAND=$(kubectl get pod sidecar-pod -n troubleshooting -o jsonpath="{.spec.${SIDECAR_LIST}[?(@.name==\"sidecar\")].command[*]}" 2>/dev/null)
ARGS=$(kubectl get pod sidecar-pod -n troubleshooting -o jsonpath="{.spec.${SIDECAR_LIST}[?(@.name==\"sidecar\")].args[*]}" 2>/dev/null)

if [[ "$NGINX_VOLUME" == "log-volume" &&
      "$SIDECAR_VOLUME" == "log-volume" &&
      "$COMMAND $ARGS" == *"date >> /var/my-log/date.log"* ]]; then
    exit 0
else
    echo "The shared volume is not configured correctly."
    echo "Found volume in container nginx: $NGINX_VOLUME (expected: log-volume)"
    echo "Found volume in container sidecar: $SIDECAR_VOLUME (expected: log-volume)"
    echo "Found command of container sidecar: $COMMAND $ARGS (should include 'date >> /var/my-log/date.log')"
    exit 1
fi
