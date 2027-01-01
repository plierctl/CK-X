#!/bin/bash
# Question 10, step 3: a NetworkPolicy applies to the secure-db Pod
# The helper functions are explained in q10_networkpolicy.jq
cd "$(dirname "$0")" || exit 1

if ! kubectl get networkpolicy -n networking -o json |
    jq -e -L . 'include "q10_networkpolicy"; policies_for_db != []' > /dev/null; then
  echo "❌ No NetworkPolicy applies to Pods labelled app=db"
  exit 1
fi
