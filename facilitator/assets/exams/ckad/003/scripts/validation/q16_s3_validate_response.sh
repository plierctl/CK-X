#!/bin/bash
# Question 16, step 3: the Service answers requests
source "$(dirname "$0")/common.sh"

# Send a request to the Service through the API server.
if ! kubectl get --raw /api/v1/namespaces/library/services/search:80/proxy/ | grep -q "Welcome to nginx"; then
  echo "❌ the Service does not answer"
  failed=1
fi

finish
