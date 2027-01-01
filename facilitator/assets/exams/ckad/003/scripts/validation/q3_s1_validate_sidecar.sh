#!/bin/bash
# Question 3, step 1: log-tail starts before the app and keeps running
source "$(dirname "$0")/common.sh"

target deployment orders -n bakery

# A sidecar is an init container that is allowed to keep running.
sidecar='.spec.template.spec.initContainers[?(@.name=="log-tail")]'
check "image" "busybox:1.36" "$(image_field "$sidecar.image")"
check "restartPolicy" "Always" "$(field "$sidecar.restartPolicy")"

finish
