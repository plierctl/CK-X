#!/bin/bash
# Question 5, step 3: invoice is back on its last working revision
source "$(dirname "$0")/common.sh"

target deployment invoice -n finance

check "image" "nginx:1.26-alpine" "$(image_field .spec.template.spec.containers[0].image)"
check_rollout 2

finish
