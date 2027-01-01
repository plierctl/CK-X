#!/bin/bash
# Question 6, step 3: the production version is running
source "$(dirname "$0")/common.sh"

target service prod-catalog -n catalog-prod
target deployment prod-catalog -n catalog-prod

check "image" "nginx:1.27-alpine" "$(image_field .spec.template.spec.containers[0].image)"
check_rollout 3

finish
