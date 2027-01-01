#!/bin/bash
# Question 11, step 3: the container runs as UID 1000
source "$(dirname "$0")/common.sh"

target pod secure-app -n security

# A container-level setting overrides the Pod-level one.
uid=$(field .spec.containers[0].securityContext.runAsUser)
if [ -z "$uid" ]; then
  uid=$(field .spec.securityContext.runAsUser)
fi

check "runAsUser" "1000" "$uid"

finish
