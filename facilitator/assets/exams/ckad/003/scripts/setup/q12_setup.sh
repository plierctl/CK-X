#!/bin/bash

# Setup for question 12. Running it again resets the question.
kubectl delete namespace edge --ignore-not-found
kubectl create namespace edge
kubectl label namespace edge pod-security.kubernetes.io/enforce=restricted
kubectl create deployment gateway -n edge --image=busybox:1.36 --replicas=2 -- sleep 3600
