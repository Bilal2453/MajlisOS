#! /bin/env bash

if [[ $EUID -ne 0 ]]; then
    echo "Error: Root privileges are required for building the image." >&2
    exit 1
fi

# run the build
~/.local/bin/bluebuild build recipes/recipe.yml

# ensure a local registry is running on localhost
podman run -d -p 5000:5000 --name local-registry registry:2 &> /dev/null

# tag and push the built image to the local registry
podman tag localhost/majlisos:latest localhost:5000/majlisos:latest
podman push --tls-verify=false localhost:5000/majlisos:latest
