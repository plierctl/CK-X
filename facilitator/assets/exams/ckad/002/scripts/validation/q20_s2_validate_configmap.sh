#!/bin/bash

# Validate that the ConfigMap has the keys DB_HOST and DB_PORT. The question does not prescribe their values.
DB_HOST=$(kubectl get configmap app-config -n pod-configuration -o jsonpath='{.data.DB_HOST}' 2>/dev/null)
DB_PORT=$(kubectl get configmap app-config -n pod-configuration -o jsonpath='{.data.DB_PORT}' 2>/dev/null)

if [[ "$DB_HOST" != "" && "$DB_PORT" != "" ]]; then
    exit 0
else
    echo "ConfigMap 'app-config' does not have the correct keys."
    echo "Found DB_HOST: $DB_HOST (expected: any value)"
    echo "Found DB_PORT: $DB_PORT (expected: any value)"
    exit 1
fi
