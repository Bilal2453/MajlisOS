#! /bin/env bash

./build/build.sh

image-builder build \
    --with-metrics \
    --blueprint ./build/blueprint.toml \
    --output-dir ./build/output \
    --bootc-ref localhost/majlisos:latest_linux_amd64 \
    --bootc-default-fs ext4 \
    qcow2
