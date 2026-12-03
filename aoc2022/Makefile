MAKEFLAGS += --no-print-directory

day ?= 1
N ?= 17

deps:
	uv sync

run:
	uv run python -m day$(day).solution

run-all:
	
	@for i in $$(seq 1 $(N)); do \
		echo "====================="; \
		echo "===== day $$i ======"; \
		echo "====================="; \
		make run day=$$i; \
	done
