# Spec: 8-bit counter (example design)

## Ports
| Port | Dir | Width | Description |
| --- | --- | --- | --- |
| clk | in | 1 | Clock, rising edge |
| rst | in | 1 | Synchronous reset, active high |
| en | in | 1 | Count up by 1 when high |
| load | in | 1 | Load `d` into `q` when high |
| d | in | 8 | Value to load |
| q | out | 8 | Counter value |
| wrap | out | 1 | High when `en` is high and `q` is 255 (combinational) |

## Behaviour
- Priority on each rising clock edge: `rst` > `load` > `en`.
- Counting from 255 goes to 0.

## Targets
- Technology: ASAP7 7.5-track RVT library, typical corner (`make synth`).
- Clock: 1 GHz (1000 ps period).
- Optional comparison: SKY130 at 50 MHz (`make synth PDK=sky130`).
