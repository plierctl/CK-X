#!/bin/bash

# Validate that the error message was found
if grep -q "SMTP_HOST is not set" /tmp/exam/q8/error.txt; then
    exit 0
else
    echo "The file /tmp/exam/q8/error.txt does not contain the error message."
    exit 1
fi
