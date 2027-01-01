#!/bin/bash
# Question 5, step 2: ledger runs the new image
source "$(dirname "$0")/common.sh"

target deployment ledger -n finance

check "image" "nginx:1.27-alpine" "$(image_field .spec.template.spec.containers[0].image)"
check_rollout 3

finish
