#!/bin/bash

# Validate that the Ingress exists with the same routing
SERVICE=$(kubectl get ingress archive-web -n archive -o jsonpath='{.spec.rules[?(@.host=="archive.example.com")].http.paths[?(@.path=="/")].backend.service.name}' 2>/dev/null)
PORT=$(kubectl get ingress archive-web -n archive -o jsonpath='{.spec.rules[?(@.host=="archive.example.com")].http.paths[?(@.path=="/")].backend.service.port.number}' 2>/dev/null)

if [[ "$SERVICE" == "archive-web" &&
      "$PORT" == "80" ]]; then
    exit 0
else
    echo "Ingress 'archive-web' does not route to the correct Service."
    echo "Found Service: $SERVICE (expected: archive-web)"
    echo "Found port: $PORT (expected: 80)"
    exit 1
fi
