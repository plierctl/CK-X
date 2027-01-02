#!/bin/bash

# Setup for question 10. Running it again resets the question.
kubectl delete namespace audit --ignore-not-found
kubectl create namespace audit
kubectl create deployment inventory-reader -n audit --image=busybox:1.36 -- sleep 3600
