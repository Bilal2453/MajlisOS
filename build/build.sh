#!/usr/bin/env bash
set -euo pipefail

# ensure it's running as root
if [[ $EUID -ne 0 ]]; then
    echo "Error: Root privileges are required for building the image." >&2
    exit 1
fi

# find bluebuild executable
bluebuild=$(command -v bluebuild || echo "$HOME/.local/bin/bluebuild")
if [[ ! -e "$bluebuild" ]]; then
    echo "Error: Could not find the bluebuild executable." >&2
    exit 1
fi

# run the build
recipe="${1:-recipes/recipe.yml}"
recipe_name=$(basename "$recipe" .yml)
if [[ "$recipe_name" == "recipe" ]]; then
    tag="latest"
else
    tag="$recipe_name"
fi

"$bluebuild" build "$recipe"

# ensure a local registry is running on localhost
podman start local-registry &> /dev/null || podman run -d -p 5000:5000 --name local-registry registry:2 &> /dev/null

# tag and push the built image to the local registry
if [[ "$tag" != "latest" ]]; then
    podman tag localhost/majlisos:latest "localhost/majlisos:${tag}"
fi
podman tag "localhost/majlisos:${tag}" "localhost:5000/majlisos:${tag}"
podman push --tls-verify=false "localhost:5000/majlisos:${tag}"
