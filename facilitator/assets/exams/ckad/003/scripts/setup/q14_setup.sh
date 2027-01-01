#!/bin/bash
source "$(dirname "$0")/common.sh"

reset_namespace travel

kubectl create deployment web -n travel --image=nginx:1.26-alpine
kubectl create deployment api -n travel --image=nginx:1.26-alpine
kubectl expose deployment web -n travel --port=80
kubectl expose deployment api -n travel --port=8080 --target-port=80
