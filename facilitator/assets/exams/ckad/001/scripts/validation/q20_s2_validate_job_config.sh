#!/bin/bash

# Validate the image, the deadline and the restart settings of the Job.
# backoffLimit 0 means that the Job is not tried again after a failure.
IMAGE=$(kubectl get job hello-job -n networking -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)
DEADLINE=$(kubectl get job hello-job -n networking -o jsonpath='{.spec.activeDeadlineSeconds}' 2>/dev/null)
RESTART_POLICY=$(kubectl get job hello-job -n networking -o jsonpath='{.spec.template.spec.restartPolicy}' 2>/dev/null)
BACKOFF_LIMIT=$(kubectl get job hello-job -n networking -o jsonpath='{.spec.backoffLimit}' 2>/dev/null)

if [[ ("$IMAGE" == "busybox" || "$IMAGE" == "busybox:latest") &&
      "$DEADLINE" == "30" &&
      "$RESTART_POLICY" == "Never" &&
      "$BACKOFF_LIMIT" == "0" ]]; then
    exit 0
else
    echo "Job 'hello-job' is not configured correctly."
    echo "Found image: $IMAGE (expected: busybox)"
    echo "Found activeDeadlineSeconds: $DEADLINE (expected: 30)"
    echo "Found restartPolicy: $RESTART_POLICY (expected: Never)"
    echo "Found backoffLimit: $BACKOFF_LIMIT (expected: 0)"
    exit 1
fi
