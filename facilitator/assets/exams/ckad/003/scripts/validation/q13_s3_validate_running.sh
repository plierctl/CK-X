#!/bin/bash
# Question 13, step 3: the Pod is ready
source "$(dirname "$0")/common.sh"

target pod reporter -n reports

check "image" "busybox:1.36" "$(image_field .spec.containers[0].image)"
check "Ready condition" "True" "$(field '.status.conditions[?(@.type=="Ready")].status')"

finish
