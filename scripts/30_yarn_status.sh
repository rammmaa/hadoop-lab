#!/usr/bin/env bash
set -euo pipefail

echo "=== yarn nodes ==="
yarn node -list || true

echo "=== yarn app list ==="
yarn application -list || true

echo "Web UIs:"
echo "HDFS NameNode   http://localhost:9870"
echo "YARN RM         http://localhost:8088"
echo "NodeManager     http://localhost:8042"
echo "MR History      http://localhost:19888"
