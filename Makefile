GODOT ?= $(HOME)/.local/bin/godot-4.7.2

.NOTPARALLEL:
.PHONY: check web linux serve

check:
	$(GODOT) --headless --path . --import
	$(GODOT) --headless --path . --quit-after 120

web:
	mkdir -p build/web
	$(GODOT) --headless --path . --export-release Web build/web/index.html

linux:
	mkdir -p build/linux
	$(GODOT) --headless --path . --export-release Linux build/linux/derelict-signal.x86_64

serve:
	python3 -m http.server 3000 --bind 127.0.0.1 --directory build/web
