"""Day 1 counter tests. Replace each placeholder with your own test.

Start a 10 ns clock and reset the DUT at the beginning of each test.
Read WIDTH from the output, and sample after the rising edge has settled.
"""

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge, ReadOnly


@cocotb.test()
async def test_reset(dut):
    """Hold reset for two rising edges and check the output."""
    dut.rst.value = 1
    dut.en.value = 0
    Clock(dut.clk, 10, unit="ns").start(start_high=False)
    for i in range(0,2):
        await RisingEdge(dut.clk) #awaits for rising clock edge
        await ReadOnly() #awaits signal updates settled
        assert int(dut.count.value) ==0, "Unexpected counter value"


@cocotb.test()
async def test_counts(dut):
    """Enable counting for ten rising edges."""
    raise NotImplementedError("TODO: test increments")


@cocotb.test()
async def test_hold(dut):
    """Count for five edges, then disable counting for five more."""
    raise NotImplementedError("TODO: test hold")


@cocotb.test()
async def test_wrap(dut):
    """Count through a full period and three more edges."""
    raise NotImplementedError("TODO: test wraparound")


@cocotb.test()
async def test_reset_priority(dut):
    """Assert reset and enable on the same rising edge."""
    raise NotImplementedError("TODO: test reset priority")
