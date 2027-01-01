#!/bin/bash
# Question 2, step 1: the PersistentVolume exists. Its settings are graded in later steps.
source "$(dirname "$0")/common.sh"

target pv pv-storage

finish
