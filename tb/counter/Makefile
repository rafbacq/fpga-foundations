SIM ?= verilator
TOPLEVEL_LANG := verilog
VERILOG_SOURCES := $(abspath ../../rtl/counter.sv)
COCOTB_TOPLEVEL := counter
COCOTB_TEST_MODULES := test_counter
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

include $(shell cocotb-config --makefiles)/Makefile.sim
