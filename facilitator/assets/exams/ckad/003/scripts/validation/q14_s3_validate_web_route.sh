#!/bin/bash
# Question 14, step 3: / goes to the web Service
source "$(dirname "$0")/common.sh"

target ingress travel-ingress -n travel
path='.spec.rules[?(@.host=="travel.example.com")].http.paths[?(@.path=="/")]'

check "pathType" "Prefix" "$(field "$path.pathType")"
check "Service" "web" "$(field "$path.backend.service.name")"
check "port" "80" "$(field "$path.backend.service.port.number")"

finish
