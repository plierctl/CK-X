#!/bin/bash

# Validate that the Secret holds the token
TOKEN=$(kubectl get secret api-token -n reports -o jsonpath='{.data.token}' 2>/dev/null | base64 --decode)

if [[ "$TOKEN" == "rpt-7f3a91c2" ]]; then
    exit 0
else
    echo "Secret 'api-token' does not contain the correct token. Found: $TOKEN"
    exit 1
fi
