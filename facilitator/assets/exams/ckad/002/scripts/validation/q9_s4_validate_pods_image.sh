#!/bin/bash
# Question 9, step 3: the Deployment uses nginx:1.19
source "$(dirname "$0")/common.sh"

target deployment broken-deployment -n troubleshooting

check "image" "nginx:1.19" "$(image_field .spec.template.spec.containers[0].image)"

finish
