#!/bin/bash
# Question 4, step 1: the canary runs one Pod of the new version
source "$(dirname "$0")/common.sh"

target deployment storefront-canary -n market

check "image" "nginx:1.27-alpine" "$(image_field .spec.template.spec.containers[0].image)"
check "label app" "storefront" "$(field .spec.template.metadata.labels.app)"
check "label track" "canary" "$(field .spec.template.metadata.labels.track)"
check_rollout 1

finish
