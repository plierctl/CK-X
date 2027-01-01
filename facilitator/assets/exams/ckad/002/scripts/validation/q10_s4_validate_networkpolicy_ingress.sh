#!/bin/bash
# Question 10, step 4: the only allowed ingress is from role=frontend on TCP 5432
# The helper functions are explained in q10_networkpolicy.jq
cd "$(dirname "$0")" || exit 1

if ! kubectl get networkpolicy -n networking -o json |
    jq -e -L . 'include "q10_networkpolicy"; ingress_rules | only_allow("from"; "frontend"; 5432)' > /dev/null; then
  echo "❌ Ingress must be allowed only from role=frontend on TCP 5432"
  exit 1
fi
