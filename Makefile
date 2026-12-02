.DEFAULT_GOAL := help

.PHONY: help setup export check docs

help:
	@printf '%s\n' 'make setup   Build the Docker tooling image' \
		'make export  Export stale STLs and full-render photos, then refresh READMEs' \
		'make check   Validate model metadata' \
		'make docs    Refresh the galleries from existing exports and photos' \
		'tooling/run.sh --help  Show filters and export options'

setup:
	@tooling/setup.sh

export:
	@tooling/run.sh

check:
	@tooling/run.sh --check

docs:
	@tooling/run.sh --docs-only
