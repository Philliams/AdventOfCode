MAKEFLAGS += --no-print-directory

day ?= 7
part ?= 1
N ?= 2

build:
	opam exec -- dune build

run-part:
	OCAMLRUNPARAM=b opam exec -- dune exec ./day$(day)/part$(part).exe

run:
	OCAMLRUNPARAM=b opam exec -- dune exec ./day$(day)/part1.exe
	OCAMLRUNPARAM=b opam exec -- dune exec ./day$(day)/part2.exe


run-all:
	@for i in $$(seq 1 $(N)); do \
		$(MAKE) run day=$$i || exit $$?; \
	done
