#!/usr/bin/env bash
set -euo pipefail

recipe="${1:-recipes/recipe.yml}"
recipe_name=$(basename "$recipe" .yml)
if [[ "$recipe_name" == "recipe" ]]; then
    tag="latest"
else
    tag="$recipe_name"
fi

./build/build.sh "$recipe"

image-builder build \
    --with-metrics \
    --blueprint ./build/blueprint.toml \
    --output-dir ./build/output \
    --bootc-ref "localhost/majlisos:${tag}" \
    --bootc-default-fs ext4 \
    qcow2
