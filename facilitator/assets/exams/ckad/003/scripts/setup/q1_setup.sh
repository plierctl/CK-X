#!/bin/bash

# Setup for question 1. Running it again resets the question.
rm -rf /tmp/exam/q1
mkdir -p /tmp/exam/q1
docker image rm -f orchard-web:2.0 > /dev/null 2>&1

cat > /tmp/exam/q1/greet.sh <<'EOF'
#!/bin/sh
echo "orchard-web ${APP_VERSION:-unknown} running as user $(id -u)"
sleep 3600
EOF

cat > /tmp/exam/q1/Dockerfile <<'EOF'
FROM busybox:1.36
WORKDIR /app
COPY greet.sh .
RUN chmod 755 greet.sh
CMD ["/app/greet.sh"]
EOF
