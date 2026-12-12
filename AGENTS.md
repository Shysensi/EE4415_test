# Instructions for AI agents in this repository

This repo is a Verilog design project. You run the tools yourself through `make`
and read their output. The student writes the spec and reviews your work.

## Workflow
1. Read `docs/spec.md` before writing any code. Ask if the spec is unclear.
2. Write or update cocotb tests in `tb/` before changing RTL. Tests must be
   self-checking against a Python reference model.
3. After every RTL change run `make lint` and fix every warning.
4. Then run `make sim`. All tests must pass ("ALL TESTS PASSED").
5. Then run `make synth` (ASAP7 by default; add `PDK=sky130` only if asked). Report chip area, cell count, "No latches", and the
   timing estimate against the target clock period.
6. When reporting results, quote the summary lines of the tool output.

## Coding rules
- Synthesisable Verilog-2005 (`.v` files in `rtl/`), `default_nettype none`.
- No `initial` blocks, `#` delays or standard-cell instances in `rtl/`.
- One clock, synchronous active-high reset, unless the spec says otherwise.
- Never rely on looking at waveforms to decide whether a test passed.

## Never
- Never edit `lib/`, `scripts/`, `.devcontainer/` or the top-level `Makefile`
  unless the student asks you to.
- Never weaken, skip or delete a test to make it pass; explain the failure instead.
- Never run `git push`.
