#!/bin/bash
# Question 14, step 2: /api goes to the api Service
source "$(dirname "$0")/common.sh"

target ingress travel-ingress -n travel
path='.spec.rules[?(@.host=="travel.example.com")].http.paths[?(@.path=="/api")]'

check "pathType" "Prefix" "$(field "$path.pathType")"
check "Service" "api" "$(field "$path.backend.service.name")"
check "port" "8080" "$(field "$path.backend.service.port.number")"

finish
