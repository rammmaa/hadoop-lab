#!/usr/bin/env bash
set -euo pipefail

hdfs dfs -ls / >/dev/null 2>&1 || true

for i in $(seq 1 60); do
  if hdfs dfs -ls / >/dev/null 2>&1; then
    echo "HDFS OK"
    exit 0
  fi
  sleep 2
done

echo "HDFS not ready"
exit 1
