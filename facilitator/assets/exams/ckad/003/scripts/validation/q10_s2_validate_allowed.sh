#!/bin/bash
# Question 10, step 2: the ServiceAccount can do what the application needs
source "$(dirname "$0")/common.sh"

# Ask the API server what the ServiceAccount may do. Prints yes or no.
can() {
  kubectl auth can-i "$@" --as=system:serviceaccount:audit:inventory-sa 2> /dev/null
}

check "get pods" "yes" "$(can get pods -n audit)"
check "list pods" "yes" "$(can list pods -n audit)"
check "get configmaps" "yes" "$(can get configmaps -n audit)"

finish
