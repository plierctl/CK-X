#!/bin/bash
# Question 12, step 1: the container runs as user 10001
source "$(dirname "$0")/common.sh"

target deployment gateway -n edge
pod=.spec.template.spec

# A container-level setting overrides the Pod-level one.
uid=$(field $pod.containers[0].securityContext.runAsUser)
if [ -z "$uid" ]; then
  uid=$(field $pod.securityContext.runAsUser)
fi
check "runAsUser" "10001" "$uid"

finish
