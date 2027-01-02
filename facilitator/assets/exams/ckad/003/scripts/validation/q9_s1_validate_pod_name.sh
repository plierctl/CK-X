#!/bin/bash

# Validate that the failing worker was found. Spaces and empty lines do not matter.
POD=$(tr -d '[:space:]' < /tmp/exam/q9/pod.txt)

if [[ "$POD" == "worker-c" || "$POD" == "pod/worker-c" ]]; then
    exit 0
else
    echo "The file /tmp/exam/q9/pod.txt does not name the correct Pod. Found: $POD"
    exit 1
fi
