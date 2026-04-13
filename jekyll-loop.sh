#!/usr/bin/env bash
# Persistent Jekyll wrapper - restarts on crash
cd /home/jorge/ws/me/metraton.github.io
while true; do
  echo "$(date): Starting Jekyll..."
  bundle exec jekyll serve --host 0.0.0.0 --livereload 2>&1 | tee /tmp/jekyll.log
  echo "$(date): Jekyll died (exit $?), restarting in 2s..."
  sleep 2
done
