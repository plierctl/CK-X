#!/bin/bash
# Question 14, step 1: the Ingress uses the right class and host
source "$(dirname "$0")/common.sh"

target ingress travel-ingress -n travel

check "ingressClassName" "traefik" "$(field .spec.ingressClassName)"
check "host" "travel.example.com" "$(field '.spec.rules[*].host')"

finish
