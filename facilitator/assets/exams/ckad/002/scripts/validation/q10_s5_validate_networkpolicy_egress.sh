#!/bin/bash
# Question 10, step 5: the only allowed egress is to role=monitoring on TCP 8080
# The helper functions are explained in q10_networkpolicy.jq
cd "$(dirname "$0")" || exit 1

if ! kubectl get networkpolicy -n networking -o json |
    jq -e -L . 'include "q10_networkpolicy"; egress_rules | only_allow("to"; "monitoring"; 8080)' > /dev/null; then
  echo "❌ Egress must be allowed only to role=monitoring on TCP 8080"
  exit 1
fi
