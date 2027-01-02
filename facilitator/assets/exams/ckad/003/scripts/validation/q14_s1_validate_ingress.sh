#!/bin/bash

# Validate that the Ingress uses the right class and host
CLASS=$(kubectl get ingress travel-ingress -n travel -o jsonpath='{.spec.ingressClassName}' 2>/dev/null)
HOST=$(kubectl get ingress travel-ingress -n travel -o jsonpath='{.spec.rules[*].host}' 2>/dev/null)

if [[ "$CLASS" == "traefik" &&
      "$HOST" == "travel.example.com" ]]; then
    exit 0
else
    echo "Ingress 'travel-ingress' is not correct."
    echo "Found ingressClassName: $CLASS (expected: traefik)"
    echo "Found host: $HOST (expected: travel.example.com)"
    exit 1
fi
