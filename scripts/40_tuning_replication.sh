#!/usr/bin/env bash
set -euo pipefail

/scripts/00_wait.sh
hdfs dfs -mkdir -p /lab/tuning || true

dd if=/dev/urandom of=/tmp/blob.bin bs=1M count=64 status=none

hdfs dfs -rm -f /lab/tuning/blob_r1.bin >/dev/null 2>&1 || true
hdfs dfs -rm -f /lab/tuning/blob_r3.bin >/dev/null 2>&1 || true

echo "=== replication=1 upload ==="
time hdfs dfs -D dfs.replication=1 -put /tmp/blob.bin /lab/tuning/blob_r1.bin

echo "=== replication=3 upload ==="
time hdfs dfs -D dfs.replication=3 -put /tmp/blob.bin /lab/tuning/blob_r3.bin

echo "=== fsck r1 ==="
hdfs fsck /lab/tuning/blob_r1.bin -files -blocks -locations | head -n 60

echo "=== fsck r3 ==="
hdfs fsck /lab/tuning/blob_r3.bin -files -blocks -locations | head -n 60
