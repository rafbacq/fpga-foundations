# Run from fpga-foundations in WSL. The default simulator is Verilator.
SIM ?= verilator
BLOCK ?= counter

# Use the FPGA venv first so cocotb-config matches Python. On CI the tools
# are already on PATH and these local directories do not exist.
ifneq ($(wildcard $(HOME)/tools/oss-cad-suite/bin/verilator),)
export PATH := $(HOME)/venvs/fpga/bin:$(HOME)/tools/oss-cad-suite/bin:$(HOME)/tools/verible/bin:$(PATH)
endif

.PHONY: help lint test
help:
	@echo "make lint                  Run Verilator and Verible"
	@echo "make test                  Run the counter tests on Verilator"
	@echo "make test SIM=icarus       Run the counter tests on Icarus"

lint:
	verilator --lint-only -Wall rtl/$(BLOCK).sv
	verible-verilog-lint rtl/$(BLOCK).sv

test:
	$(MAKE) -C tb/$(BLOCK) sim SIM=$(SIM)
