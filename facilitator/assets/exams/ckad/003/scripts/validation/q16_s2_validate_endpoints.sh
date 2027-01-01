#!/bin/bash
# Question 16, step 2: the Service points to the port the application uses
source "$(dirname "$0")/common.sh"

target endpointslices -n library -l kubernetes.io/service-name=search

# kubectl prints an error if there are no endpoints yet.
ready=$(field '.items[*].endpoints[?(@.conditions.ready==true)].targetRef.name' 2> /dev/null | wc -w | tr -d ' ')
check "ready Pods behind the Service" "2" "$ready"
check "port on the Pods" "80" "$(field '.items[*].ports[*].port')"

finish
