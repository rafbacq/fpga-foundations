SIM ?= verilator
TOPLEVEL_LANG := verilog
VERILOG_SOURCES := $(abspath ../../rtl/debounce.sv)
COCOTB_TOPLEVEL := debounce
COCOTB_TEST_MODULES := test_debounce
SIM_BUILD := sim_build/$(SIM)
COCOTB_RESULTS_FILE := $(SIM_BUILD)/results.xml

# The local OSS CAD Suite vvp launcher sets PYTHONHOME to its bundled
# Python. Use the underlying simulator with the WSL venv instead.
CAD := $(HOME)/tools/oss-cad-suite
ifeq ($(SIM),icarus)
ifeq ($(shell command -v iverilog),$(CAD)/bin/iverilog)
ICARUS_BIN_DIR := $(CAD)/libexec
SIM_CMD_PREFIX := $(CAD)/lib/ld-linux-x86-64.so.2 --library-path $(CAD)/lib
endif
endif

ifeq ($(SIM),icarus)
COMPILE_ARGS += -Pdebounce.STABLE_CYCLES=8
else ifeq ($(SIM),verilator)
COMPILE_ARGS += -GSTABLE_CYCLES=8
endif

include $(shell cocotb-config --makefiles)/Makefile.sim
