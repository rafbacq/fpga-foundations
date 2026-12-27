# Run from the repository root in WSL. Set BLOCK to select one unit.
SIM ?= verilator
TOP ?= top
VIVADO_BAT ?= C:\AMDDesignTools\2026.2\Vivado\bin\vivado.bat
BLOCKS := $(if $(BLOCK),$(BLOCK),$(notdir $(patsubst %/,%,$(dir $(wildcard tb/*/Makefile)))))
RTL := $(if $(BLOCK),rtl/$(BLOCK).sv,$(wildcard rtl/*.sv))

# Keep the WSL venv before the bundled Python. GitHub uses the setup action.
ifneq ($(wildcard $(HOME)/tools/oss-cad-suite/bin/verilator),)
export PATH := $(HOME)/venvs/fpga/bin:$(HOME)/tools/oss-cad-suite/bin:$(HOME)/tools/verible/bin:$(PATH)
endif

.PHONY: help lint test bit
help:
	@echo "make lint                    Lint RTL and check the board hierarchy"
	@echo "make test                    Run available suites on Verilator"
	@echo "make test SIM=icarus         Run available suites on Icarus"
	@echo "make test BLOCK=counter      Run just the counter tests"
	@echo "make bit                     Build the PYNQ-Z2 bitstream in Windows Vivado"

lint:
	@set -e; for src in $(RTL); do \
		verilator --lint-only -Wall "$$src"; \
		verible-verilog-lint "$$src"; \
	done
ifeq ($(strip $(BLOCK)),)
	verible-verilog-lint boards/pynq_z2/top.sv
	# The board has intentionally unused buttons, output ports and counter bits.
	verilator --lint-only --top-module top boards/pynq_z2/top.sv rtl/counter.sv rtl/debounce.sv
endif

test:
	@set -e; ran=0; for block in $(BLOCKS); do \
		if ! test -s "tb/$$block/test_$$block.py"; then \
			echo "Missing or empty: tb/$$block/test_$$block.py"; \
			if test "$$block" = debounce && test -z "$(BLOCK)"; then \
				echo "Skipping the empty debounce placeholder"; continue; \
			fi; \
			exit 1; \
		fi; \
		echo "Testing $$block on $(SIM)"; \
		$(MAKE) -C "tb/$$block" sim SIM="$(SIM)"; \
		ran=1; \
	done; \
	test "$$ran" = 1 || { echo "No test suites found"; exit 1; }

# Run the checkout's own Tcl script. An older bitstream cannot prove success.
bit: scripts/build.tcl
	@test "$(TOP)" = top || { echo "This build supports TOP=top only"; exit 1; }
	@test -s "$<" || { echo "Empty $<"; exit 1; }
	@mkdir -p build reports
	@touch build/.bit-started
	cmd.exe /d /c call '$(VIVADO_BAT)' -mode batch -source scripts/build.tcl -log build/vivado.log -journal build/vivado.jou
	@test -s build/top.bit && test build/top.bit -nt build/.bit-started || { echo "No fresh bitstream. Check build/vivado.log"; exit 1; }
	@echo "Built build/top.bit. Review timing in reports/top_timing.rpt."
