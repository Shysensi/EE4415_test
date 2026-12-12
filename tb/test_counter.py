"""Self-checking cocotb tests for rtl/counter.v (cocotb 2.x)."""

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, Timer

WIDTH = 8
MAX = (1 << WIDTH) - 1


class CounterModel:
    """Python reference model: same behaviour as the spec."""

    def __init__(self):
        self.q = 0

    def step(self, rst, load, en, d):
        if rst:
            self.q = 0
        elif load:
            self.q = d
        elif en:
            self.q = (self.q + 1) & MAX


async def setup(dut):
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    dut.load.value = 0
    dut.en.value = 0
    dut.d.value = 0
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0


@cocotb.test()
async def test_reset(dut):
    """q is 0 after reset."""
    await setup(dut)
    assert dut.q.value.to_unsigned() == 0, f"q={dut.q.value} after reset"


@cocotb.test()
async def test_wraps_at_max(dut):
    """Counting from MAX goes back to 0 and wrap is high at MAX."""
    await setup(dut)
    dut.load.value = 1
    dut.d.value = MAX
    await FallingEdge(dut.clk)
    assert dut.q.value.to_unsigned() == MAX, f"load failed, q={dut.q.value}"
    dut.load.value = 0
    dut.en.value = 1
    await Timer(1, unit="ns")  # let the combinational output settle
    assert int(dut.wrap.value) == 1, "wrap should be high when q == MAX and en == 1"
    await FallingEdge(dut.clk)
    assert dut.q.value.to_unsigned() == 0, f"expected wrap to 0, got {dut.q.value}"


@cocotb.test()
async def test_random(dut):
    """1000 cycles of random rst/load/en/d checked against the model."""
    await setup(dut)
    model = CounterModel()
    random.seed(1)

    for cycle in range(1000):
        rst = int(random.random() < 0.02)
        load = int(random.random() < 0.10)
        en = int(random.random() < 0.70)
        d = random.randint(0, MAX)

        dut.rst.value = rst
        dut.load.value = load
        dut.en.value = en
        dut.d.value = d

        # Inputs are applied between edges; at the next falling edge the
        # combinational output still reflects them, and q has updated once.
        q_before = model.q
        model.step(rst, load, en, d)
        await FallingEdge(dut.clk)

        got_q = dut.q.value.to_unsigned()
        assert got_q == model.q, (
            f"cycle {cycle}: rst={rst} load={load} en={en} d={d} "
            f"q was {q_before}, expected {model.q}, got {got_q}"
        )
        exp_wrap = int(en and model.q == MAX)
        assert int(dut.wrap.value) == exp_wrap, (
            f"cycle {cycle}: wrap expected {exp_wrap}, got {dut.wrap.value}"
        )
