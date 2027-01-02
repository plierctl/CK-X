#!/bin/bash

# Validate that the postStart hook writes the welcome file
COMMAND=$(kubectl get pod lifecycle-pod -n pod-lifecycle -o jsonpath='{.spec.containers[0].lifecycle.postStart.exec.command[*]}' 2>/dev/null)

if [[ "$COMMAND" == *"Welcome to the pod!"* && "$COMMAND" == *"/usr/share/nginx/html/welcome.txt"* ]]; then
    exit 0
else
    echo "The postStart hook is not correct."
    echo "Found command: $COMMAND"
    echo "It should write 'Welcome to the pod!' to /usr/share/nginx/html/welcome.txt"
    exit 1
fi
