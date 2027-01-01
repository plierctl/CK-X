#!/bin/bash
# Helpers shared by the setup scripts in this folder. Every setup can be run again to reset its question.

# Delete the namespace if it exists, then create it empty.
reset_namespace() {
  kubectl delete namespace "$1" --ignore-not-found --wait=true
  kubectl create namespace "$1"
}

# Create an empty working folder for a question, for example /tmp/exam/q1.
reset_folder() {
  rm -rf "$1"
  mkdir -p "$1"
}
