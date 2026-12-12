# cocotb testbench makefile (cocotb 2.x variable names).
# Usually run from the top level with `make sim` or `make sim SIM=verilator`.

SIM ?= icarus
TOPLEVEL_LANG = verilog
VERILOG_SOURCES = $(wildcard $(CURDIR)/../rtl/*.v)
COCOTB_TOPLEVEL ?= counter
COCOTB_TEST_MODULES ?= test_counter

# Write a waveform file (sim_build/*.fst) for viewing in Surfer or GTKWave.
WAVES ?= 1

include $(shell cocotb-config --makefiles)/Makefile.sim
