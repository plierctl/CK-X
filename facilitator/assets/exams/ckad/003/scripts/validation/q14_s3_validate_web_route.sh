#!/bin/bash

# Validate that / goes to the web Service
PATH_TYPE=$(kubectl get ingress travel-ingress -n travel -o jsonpath='{.spec.rules[?(@.host=="travel.example.com")].http.paths[?(@.path=="/")].pathType}' 2>/dev/null)
SERVICE=$(kubectl get ingress travel-ingress -n travel -o jsonpath='{.spec.rules[?(@.host=="travel.example.com")].http.paths[?(@.path=="/")].backend.service.name}' 2>/dev/null)
PORT=$(kubectl get ingress travel-ingress -n travel -o jsonpath='{.spec.rules[?(@.host=="travel.example.com")].http.paths[?(@.path=="/")].backend.service.port.number}' 2>/dev/null)

if [[ "$PATH_TYPE" == "Prefix" &&
      "$SERVICE" == "web" &&
      "$PORT" == "80" ]]; then
    exit 0
else
    echo "The path / is not routed correctly."
    echo "Found pathType: $PATH_TYPE (expected: Prefix)"
    echo "Found Service: $SERVICE (expected: web)"
    echo "Found port: $PORT (expected: 80)"
    exit 1
fi
