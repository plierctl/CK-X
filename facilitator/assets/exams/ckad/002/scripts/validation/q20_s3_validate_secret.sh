#!/bin/bash

# Validate that the Secret has the keys API_KEY and API_SECRET. The question does not prescribe their values.
API_KEY=$(kubectl get secret app-secret -n pod-configuration -o jsonpath='{.data.API_KEY}' 2>/dev/null)
API_SECRET=$(kubectl get secret app-secret -n pod-configuration -o jsonpath='{.data.API_SECRET}' 2>/dev/null)

if [[ "$API_KEY" != "" && "$API_SECRET" != "" ]]; then
    exit 0
else
    echo "Secret 'app-secret' does not have the correct keys."
    echo "Found API_KEY: $API_KEY (expected: any value)"
    echo "Found API_SECRET: $API_SECRET (expected: any value)"
    exit 1
fi
