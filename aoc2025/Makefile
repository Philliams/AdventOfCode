MAKEFLAGS += --no-print-directory

day ?= 1
part ?= 1
N ?= 12

deps:
	julia --project=. -e "using Pkg; Pkg.instantiate()"

run-part:
	julia --project=. day$(day)/part$(part).jl

run:
	julia --project=. day$(day)/part1.jl
	julia --project=. day$(day)/part2.jl

run-all:
	
	@for i in $$(seq 1 $(N)); do \
		echo "====================="; \
		echo "===== day $$i ======"; \
		echo "====================="; \
		make run day=$$i; \
	done



