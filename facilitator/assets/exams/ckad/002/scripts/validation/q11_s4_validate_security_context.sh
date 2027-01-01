#!/bin/bash
# Question 11, step 4: the container is non-root and read-only, with no capabilities
source "$(dirname "$0")/common.sh"

target pod secure-app -n security
context=.spec.containers[0].securityContext

check "runAsNonRoot" "true" "$(field $context.runAsNonRoot)"
check "readOnlyRootFilesystem" "true" "$(field $context.readOnlyRootFilesystem)"
check "added capabilities" "" "$(field "$context.capabilities.add[*]")"

# ALL must be in the list. Naming other capabilities as well is harmless.
dropped=$(field "$context.capabilities.drop[*]")
if [[ " $dropped " != *" ALL "* ]]; then
  echo "❌ dropped capabilities: expected 'ALL', found '$dropped'"
  failed=1
fi

finish
