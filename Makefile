# NookNook's Subs & Pubs - Makefile

GODOT ?= $(shell command -v godot 2>/dev/null || command -v godot4 2>/dev/null || echo godot)
PYTHON ?= python3

.PHONY: lsp editor run import test build-web check-deadcode check-coverage check precommit

lsp:
	$(GODOT) --headless --editor --lsp-port 6005 --path .

editor:
	$(GODOT) --editor --path .

run:
	$(GODOT) --path .

import:
	$(GODOT) --headless --import --quit

build-web: import
	mkdir -p build/web
	$(GODOT) --headless --export-release "Web" "build/web/index.html"
	touch build/web/.nojekyll

test:
	$(GODOT) --headless -s addons/gut/gut_cmdln.gd \
		-gdir=res://tests/unit,res://tests/integration \
		-ginclude_subdirs -gexit

check-deadcode:
	$(PYTHON) scripts/check_deadcode.py

check-coverage:
	$(PYTHON) scripts/check_coverage.py

check: check-deadcode check-coverage test
	@echo "All checks passed."

precommit: check
