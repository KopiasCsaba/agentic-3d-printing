#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
if [[ ${1:-} == --native ]]; then
    shift
    if [[ ! -x tooling/.venv/bin/python ]]; then tooling/setup.sh --native; fi
    exec tooling/.venv/bin/python tooling/build.py "$@"
fi

if [[ -n ${DOCKER_HOST:-} ]]; then export DOCKER_HOST; fi
image=3dprint-models-tooling:local
if ! docker image inspect "$image" >/dev/null 2>&1; then tooling/setup.sh; fi

# Container root maps to the daemon user's UID on rootless Docker/Podman.
security_options=$(docker info --format '{{json .SecurityOptions}}')
case "$security_options" in
    *rootless*) render_user=0:0 ;;
    *) render_user="$(id -u):$(id -g)" ;;
esac
exec docker run --rm --init --user "$render_user" \
    -v "$(pwd):/workspace" "$image" "$@"
