#!/bin/bash
# Question 7, step 3: the Ingress exists with the same routing
source "$(dirname "$0")/common.sh"

target ingress archive-web -n archive

path='.spec.rules[?(@.host=="archive.example.com")].http.paths[?(@.path=="/")]'
check "Service" "archive-web" "$(field "$path.backend.service.name")"
check "port" "80" "$(field "$path.backend.service.port.number")"

finish
