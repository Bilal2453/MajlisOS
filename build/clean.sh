#!/usr/bin/env bash
# Generated with Gemini Neon 4
set -euo pipefail

# ensure it's running as root
if [[ $EUID -ne 0 ]]; then
    echo "Error: Root privileges are required for cleaning build images." >&2
    exit 1
fi

mapfile -t images < <(
    podman images --format '{{.Repository}}:{{.Tag}}' \
        | grep -E '^(localhost(/|:5000/)majlisos):' || true
)

if [[ ${#images[@]} -eq 0 ]]; then
    echo "No MajlisOS images found."
else
    echo "Removing MajlisOS images:"
    printf '  %s\n' "${images[@]}"
    podman rmi -f "${images[@]}"
fi

echo "Pruning dangling images..."
podman image prune -f
