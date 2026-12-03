MAKEFLAGS += --no-print-directory

year ?= 2025
YEARS := $(patsubst aoc%/Makefile,%,$(wildcard aoc*/Makefile))

run-all:
	make -C aoc$(year) -f Makefile run-all
