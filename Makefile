# Fixed targets the student and the AI agent both use.
#   make check   - show tool versions (runs automatically when the codespace is created)
#   make lint    - Verilator lint, all warnings on
#   make sim     - cocotb tests (SIM=icarus by default, or SIM=verilator)
#   make synth   - Yosys synthesis, area report + rough timing estimate
#                  (PDK=asap7 default, 7 nm FinFET; or PDK=sky130 for 130 nm)
#   make all     - lint, sim, synth
#   make clean   - delete generated files

TOP      ?= counter
SIM      ?= icarus
# Cell library: asap7 (7 nm FinFET, predictive) or sky130 (130 nm, real foundry).
PDK      ?= asap7
LIB_DIR  := lib/$(PDK)

# Target clock period in ps (default 1 GHz for asap7, 50 MHz for sky130).
ifeq ($(PDK),asap7)
CLOCK_PS ?= 1000
else
CLOCK_PS ?= 20000
endif
RTL      := $(wildcard rtl/*.v)

export TOP RTL LIB_DIR CLOCK_PS

.PHONY: all check lint sim synth clean

all: lint sim synth

check:
	@yosys -V
	@verilator --version
	@iverilog -V 2>&1 | head -n 1
	@python3 -c "import cocotb; print('cocotb', cocotb.__version__)"

lint:
	verilator --lint-only -Wall --top-module $(TOP) $(RTL)
	@echo "LINT PASSED"

sim:
	$(MAKE) -C tb SIM=$(SIM) COCOTB_TOPLEVEL=$(TOP)
	@! grep -q "<failure" tb/results.xml && echo "ALL TESTS PASSED" || (echo "TESTS FAILED"; exit 1)

synth:
	@mkdir -p build
	yosys -q -l build/synth.log -c scripts/synth.tcl
	@echo "---- Area (build/area.rpt) ----"
	@grep -E "Chip area|cells$$" build/area.rpt || true
	@grep -qi latch build/area.rpt && echo "WARNING: latch inferred" || echo "No latches"
	@echo "---- Timing estimate (ABC, logic between flip-flops only) ----"
	@grep -o "Delay = *[0-9.]* ps" build/synth.log | tail -n 1
	@echo "Library: $(PDK)   Target clock period: $(CLOCK_PS) ps"

clean:
	rm -rf build tb/sim_build tb/results.xml tb/__pycache__ tb/*.fst tb/*.vcd
