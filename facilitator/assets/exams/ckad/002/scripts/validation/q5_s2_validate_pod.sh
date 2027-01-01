#!/bin/bash
# Question 5, step 2: the Pod uses the nginx image
source "$(dirname "$0")/common.sh"

target pod probes-pod -n observability

check "image" "nginx" "$(image_field .spec.containers[0].image)"

finish
