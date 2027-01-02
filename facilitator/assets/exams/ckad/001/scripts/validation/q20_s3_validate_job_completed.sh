#!/bin/bash

# Validate that the Job completed and printed the message
COMPLETE=$(kubectl get job hello-job -n networking -o jsonpath='{.status.conditions[?(@.type=="Complete")].status}' 2>/dev/null)
OUTPUT=$(kubectl logs job/hello-job -n networking 2>/dev/null)

if [[ "$COMPLETE" == "True" && "$OUTPUT" == *"Hello from Kubernetes job!"* ]]; then
    exit 0
else
    echo "Job 'hello-job' did not complete correctly."
    echo "Found Complete condition: $COMPLETE (expected: True)"
    echo "Found output: $OUTPUT (should include 'Hello from Kubernetes job!')"
    exit 1
fi
