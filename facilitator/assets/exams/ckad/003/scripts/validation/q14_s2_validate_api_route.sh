#!/bin/bash

# Validate that /api goes to the api Service
PATH_TYPE=$(kubectl get ingress travel-ingress -n travel -o jsonpath='{.spec.rules[?(@.host=="travel.example.com")].http.paths[?(@.path=="/api")].pathType}' 2>/dev/null)
SERVICE=$(kubectl get ingress travel-ingress -n travel -o jsonpath='{.spec.rules[?(@.host=="travel.example.com")].http.paths[?(@.path=="/api")].backend.service.name}' 2>/dev/null)
PORT=$(kubectl get ingress travel-ingress -n travel -o jsonpath='{.spec.rules[?(@.host=="travel.example.com")].http.paths[?(@.path=="/api")].backend.service.port.number}' 2>/dev/null)

if [[ "$PATH_TYPE" == "Prefix" &&
      "$SERVICE" == "api" &&
      "$PORT" == "8080" ]]; then
    exit 0
else
    echo "The path /api is not routed correctly."
    echo "Found pathType: $PATH_TYPE (expected: Prefix)"
    echo "Found Service: $SERVICE (expected: api)"
    echo "Found port: $PORT (expected: 8080)"
    exit 1
fi
