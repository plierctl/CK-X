#!/bin/bash
# Question 12, step 2: the container has no extra privileges
source "$(dirname "$0")/common.sh"

target deployment gateway -n edge
container=.spec.template.spec.containers[0].securityContext

check "allowPrivilegeEscalation" "false" "$(field $container.allowPrivilegeEscalation)"
check "dropped capabilities" "ALL" "$(field "$container.capabilities.drop[*]")"

finish
