MAKEFLAGS += --no-print-directory

year ?= 2025
YEARS := $(patsubst aoc%/Makefile,%,$(wildcard aoc*/Makefile))

.DEFAULT_GOAL := run-all
.PHONY: run-all run run-part deps build

run-all run run-part deps build:
	$(MAKE) -C aoc$(year) $@
