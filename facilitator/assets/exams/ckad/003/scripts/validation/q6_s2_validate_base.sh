#!/bin/bash
# Question 6, step 2: the overlay builds on the base, and the base was not changed
source "$(dirname "$0")/common.sh"

if ! grep -rqE '\.\./\.\./base/?"?$' /tmp/exam/q6/overlays/prod; then
  echo "❌ the overlay does not use ../../base"
  failed=1
fi

base=$(kubectl kustomize /tmp/exam/q6/base)
check "base replicas" "1" "$(sed -n 's/^ *replicas: //p' <<< "$base")"
check "base image" "nginx:1.26-alpine" "$(sed -n 's/^.* image: //p' <<< "$base")"

finish
