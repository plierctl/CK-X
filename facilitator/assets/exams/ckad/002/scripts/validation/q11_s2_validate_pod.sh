#!/bin/bash

# Validate that the container runs "sleep 3600" in the image busybox:1.36
IMAGE=$(kubectl get pod secure-app -n security -o jsonpath='{.spec.containers[0].image}' 2>/dev/null)

# The command can be split between command and args, so put them together
COMMAND=$(kubectl get pod secure-app -n security -o jsonpath='{.spec.containers[0].command[*]}' 2>/dev/null)
ARGS=$(kubectl get pod secure-app -n security -o jsonpath='{.spec.containers[0].args[*]}' 2>/dev/null)
FULL_COMMAND=$(echo $COMMAND $ARGS)

if [[ "$IMAGE" != "busybox:1.36" ]]; then
    echo "Pod 'secure-app' does not use the correct image. Found: $IMAGE (expected: busybox:1.36)"
    exit 1
fi

# Running the command through a shell is fine too
if [[ "$FULL_COMMAND" == "sleep 3600" ||
      "$FULL_COMMAND" == "/bin/sleep 3600" ||
      "$FULL_COMMAND" == "sh -c sleep 3600" ||
      "$FULL_COMMAND" == "/bin/sh -c sleep 3600" ]]; then
    exit 0
else
    echo "Pod 'secure-app' does not run the correct command. Found: $FULL_COMMAND (expected: sleep 3600)"
    exit 1
fi
