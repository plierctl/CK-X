#!/bin/bash
# Question 6, step 1: the overlay produces the production settings
source "$(dirname "$0")/common.sh"

rendered=$(kubectl kustomize /tmp/exam/q6/overlays/prod)

for line in "name: prod-catalog" "namespace: catalog-prod" "replicas: 3" "image: nginx:1.27-alpine"; do
  if ! grep -q "$line\$" <<< "$rendered"; then
    echo "❌ the overlay output has no line '$line'"
    failed=1
  fi
done

finish
