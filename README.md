# Agentic Verilog starter (open-source flow)

Open this repo in GitHub Codespaces: **Code → Codespaces → Create codespace on main**.
The first start builds the tool image and takes several minutes.

| Command | What it does |
| --- | --- |
| `make check` | Show tool versions |
| `make lint` | Verilator lint with all warnings |
| `make sim` | cocotb tests with Icarus (`make sim SIM=verilator` for Verilator) |
| `make synth` | Yosys synthesis to ASAP7 (7 nm FinFET): area, latch check, timing estimate; target 1 GHz |
| `make synth PDK=sky130` | Same, with the SKY130 130 nm library; target 50 MHz |
| `make all` | lint + sim + synth |
| `make clean` | Delete generated files |

Waveforms: after `make sim`, open `tb/sim_build/counter.fst` (right-click → Open With → Surfer).

Tools: OSS CAD Suite (pinned in `.devcontainer/Dockerfile`).
Cell libraries (typical corner), copied from OpenROAD-flow-scripts:
- `lib/sky130/`: SkyWater SKY130 `sky130_fd_sc_hd`, 130 nm, real foundry process (Apache-2.0).
- `lib/asap7/`: ASAP7 7.5-track RVT library, 7 nm FinFET, predictive (not manufacturable),
  from Arizona State University and Arm (BSD-3-Clause).

The timing number from `make synth` is an estimate from ABC, not full static timing
analysis. Sign-off timing is done later on the school server.
