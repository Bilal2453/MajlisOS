#!/usr/bin/env bash
set -euo pipefail

./build/build.sh "$@"

image-builder build \
    --with-metrics \
    --blueprint ./build/blueprint.toml \
    --output-dir ./build/output \
    --bootc-ref localhost/majlisos:latest \
    --bootc-default-fs ext4 \
    qcow2
