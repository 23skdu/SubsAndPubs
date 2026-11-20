# NookNook's Subs & Pubs - Makefile

GODOT ?= $(shell command -v godot 2>/dev/null || command -v godot4 2>/dev/null || echo godot)

.PHONY: lsp editor run import test

lsp:
	$(GODOT) --headless --editor --lsp-port 6005 --path .

editor:
	$(GODOT) --editor --path .

run:
	$(GODOT) --path .

import:
	$(GODOT) --headless --import --quit

test:
	$(GODOT) --headless -s addons/gut/gut_cmdln.gd \
		-gdir=res://tests/unit,res://tests/integration \
		-ginclude_subdirs -gexit
