#!/bin/bash
# Question 4, step 3: the Service sends traffic to both versions
source "$(dirname "$0")/common.sh"

# List the Pods that receive traffic from the Service. kubectl prints an error if there are none yet.
target endpointslices -n market -l kubernetes.io/service-name=storefront
pods=$(field '.items[*].endpoints[?(@.conditions.ready==true)].targetRef.name' 2> /dev/null | tr ' ' '\n')

check "stable Pods behind the Service" "4" "$(grep -c '^storefront-stable-' <<< "$pods")"
check "canary Pods behind the Service" "1" "$(grep -c '^storefront-canary-' <<< "$pods")"

finish
