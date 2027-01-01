#!/bin/bash
# Question 9, step 2: all three replicas run the current version of the Deployment and are available
source "$(dirname "$0")/common.sh"

target deployment broken-deployment -n troubleshooting

# If these differ, Kubernetes has not processed the latest edit yet and the counts below are out of date.
check "observedGeneration" "$(field .metadata.generation)" "$(field .status.observedGeneration)"

check "requested replicas" "3" "$(field .spec.replicas)"
check "current replicas" "3" "$(field .status.replicas)"
check "updated replicas" "3" "$(field .status.updatedReplicas)"
check "ready replicas" "3" "$(field .status.readyReplicas)"
check "available replicas" "3" "$(field .status.availableReplicas)"

finish
