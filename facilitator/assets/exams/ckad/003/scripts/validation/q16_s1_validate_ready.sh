#!/bin/bash
# Question 16, step 1: the search Pods are ready
source "$(dirname "$0")/common.sh"

target deployment search -n library

check "image" "nginx:1.26-alpine" "$(image_field .spec.template.spec.containers[0].image)"
check_rollout 2

finish
