#!/bin/bash

# Setup for question 2. Running it again resets the question.
kubectl delete namespace fleet --ignore-not-found
kubectl create namespace fleet
