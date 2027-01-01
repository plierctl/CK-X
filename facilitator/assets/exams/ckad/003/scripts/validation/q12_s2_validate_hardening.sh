#!/bin/bash
# Question 12, step 2: the container has no extra privileges
source "$(dirname "$0")/common.sh"

target deployment gateway -n edge
container=.spec.template.spec.containers[0].securityContext

check "allowPrivilegeEscalation" "false" "$(field $container.allowPrivilegeEscalation)"

# ALL must be in the list. Naming other capabilities as well is harmless.
dropped=$(field "$container.capabilities.drop[*]")
if [[ " $dropped " != *" ALL "* ]]; then
  echo "❌ dropped capabilities: expected 'ALL', found '$dropped'"
  failed=1
fi

finish
