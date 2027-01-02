#!/bin/bash

# Validate that the host api.example.com goes to api-service on port 80
SERVICE=$(kubectl get ingress api-ingress -n networking -o jsonpath='{.spec.rules[?(@.host=="api.example.com")].http.paths[*].backend.service.name}' 2>/dev/null)
PORT=$(kubectl get ingress api-ingress -n networking -o jsonpath='{.spec.rules[?(@.host=="api.example.com")].http.paths[*].backend.service.port.number}' 2>/dev/null)

if [[ "$SERVICE" == "api-service" &&
      "$PORT" == "80" ]]; then
    exit 0
else
    echo "Ingress 'api-ingress' does not route to the correct Service."
    echo "Found Service: $SERVICE (expected: api-service)"
    echo "Found port: $PORT (expected: 80)"
    exit 1
fi
