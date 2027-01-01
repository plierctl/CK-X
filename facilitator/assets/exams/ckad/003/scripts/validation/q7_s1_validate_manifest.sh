#!/bin/bash
# Question 7, step 1: the new manifest only uses APIs this cluster has
source "$(dirname "$0")/common.sh"

if grep -q "v1beta1" /tmp/exam/q7/fixed.yaml; then
  echo "❌ fixed.yaml still uses a v1beta1 API"
  failed=1
fi

# Ask the API server to check the file without changing anything.
if ! kubectl apply --dry-run=server -f /tmp/exam/q7/fixed.yaml; then
  echo "❌ the cluster does not accept fixed.yaml"
  failed=1
fi

finish
