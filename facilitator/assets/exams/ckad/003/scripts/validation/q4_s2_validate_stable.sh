#!/bin/bash
# Question 4, step 2: the stable version runs the other four Pods
source "$(dirname "$0")/common.sh"

target deployment storefront-stable -n market

check "image" "nginx:1.26-alpine" "$(image_field .spec.template.spec.containers[0].image)"
check_rollout 4

finish
