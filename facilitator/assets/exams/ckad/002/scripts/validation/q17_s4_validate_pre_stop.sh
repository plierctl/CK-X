#!/bin/bash

# Validate that the preStop hook waits for 10 seconds.
# It can run the sleep command, or use the built-in sleep action.
COMMAND=$(kubectl get pod lifecycle-pod -n pod-lifecycle -o jsonpath='{.spec.containers[0].lifecycle.preStop.exec.command[*]}' 2>/dev/null)
SLEEP_SECONDS=$(kubectl get pod lifecycle-pod -n pod-lifecycle -o jsonpath='{.spec.containers[0].lifecycle.preStop.sleep.seconds}' 2>/dev/null)

if [[ "$COMMAND" == *"sleep 10" || "$SLEEP_SECONDS" == "10" ]]; then
    exit 0
else
    echo "The preStop hook does not wait for 10 seconds."
    echo "Found command: $COMMAND (expected: sleep 10)"
    echo "Found sleep action: $SLEEP_SECONDS (expected: 10)"
    exit 1
fi
