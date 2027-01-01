#!/bin/bash
# Question 10, step 3: the ServiceAccount can do nothing else
source "$(dirname "$0")/common.sh"

# Ask the API server what the ServiceAccount may do. Prints yes or no.
can() {
  kubectl auth can-i "$@" --as=system:serviceaccount:audit:inventory-sa 2> /dev/null
}

# Without any access at all there is nothing to limit yet.
check "list pods" "yes" "$(can list pods -n audit)"

check "delete pods" "no" "$(can delete pods -n audit)"
check "create pods" "no" "$(can create pods -n audit)"
check "list configmaps" "no" "$(can list configmaps -n audit)"
check "update configmaps" "no" "$(can update configmaps -n audit)"
check "get secrets" "no" "$(can get secrets -n audit)"
check "list pods in another namespace" "no" "$(can list pods -n default)"

finish
