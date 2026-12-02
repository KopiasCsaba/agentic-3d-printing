#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
if [[ ${1:-} == --native ]]; then
    [[ $# -eq 1 ]] || { printf '%s\n' 'Usage: tooling/setup.sh [--native]' >&2; exit 2; }
    python3 -m venv --without-pip tooling/.venv
    exit
fi
[[ $# -eq 0 ]] || { printf '%s\n' 'Usage: tooling/setup.sh [--native]' >&2; exit 2; }
if [[ -n ${DOCKER_HOST:-} ]]; then export DOCKER_HOST; fi
docker build --tag 3dprint-models-tooling:local tooling/docker
