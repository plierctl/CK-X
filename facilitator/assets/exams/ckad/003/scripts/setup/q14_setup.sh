#!/bin/bash

# Setup for question 14. Running it again resets the question.
kubectl delete namespace travel --ignore-not-found
kubectl create namespace travel

kubectl create deployment web -n travel --image=nginx:1.26-alpine
kubectl create deployment api -n travel --image=nginx:1.26-alpine
kubectl expose deployment web -n travel --port=80
kubectl expose deployment api -n travel --port=8080 --target-port=80
