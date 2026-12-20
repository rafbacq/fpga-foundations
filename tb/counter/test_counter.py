"""Day 1 counter tests. Replace each placeholder with your own test.

Start a 10 ns clock and reset the DUT at the beginning of each test.
Read WIDTH from the output, and sample after the rising edge has settled.
"""

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge, ReadOnly

#helper methods
async def initialize(dut):
    dut.rst.value = 1
    dut.en.value = 0

    Clock(dut.clk, 10, unit="ns").start(start_high=False)

    for _ in range(2):
        await RisingEdge(dut.clk)

    await FallingEdge(dut.clk)
    dut.rst.value = 0

async def read_next_count(dut):
    await RisingEdge(dut.clk)
    await ReadOnly()
    return int(dut.count.value)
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
    await initialize(dut)
    dut.en.value = 1
    for i in range(1,11):
        actual = await read_next_count(dut)
        assert actual == i, f"Expected {i}, got {actual}"

   


@cocotb.test()
async def test_hold(dut):
    """Count for five edges, then disable counting for five more."""
    #raise NotImplementedError("TODO: test hold")
    await initialize(dut)
    dut.en.value = 1
    for i in range(1,6):
        actual = await read_next_count(dut)
        assert actual ==i, f"Expected {i}, got {actual}"
    await FallingEdge(dut.clk)
    dut.en.value = 0
    for _ in range(5):
        actual = await read_next_count(dut)
        assert actual == 5, f"Expected 5, got {actual}"
    


@cocotb.test()
async def test_wrap(dut):
    """Count through a full period and three more edges."""
    #raise NotImplementedError("TODO: test wraparound")
    await initialize(dut)

    width = len(dut.count)
    num_values = 2**width 
    dut.en.value = 1
    for i in range(num_values + 3): #count for all possible to width + 3 extra cycles. testing the whole way and wrap
        expected = (i+1) % num_values
        actual = await read_next_count(dut)
        assert actual ==expected, f"Expected {expected}, found {actual}"




@cocotb.test()
async def test_reset_priority(dut):
    """Assert reset and enable on the same rising edge."""
    await initialize(dut)

    dut.en.value = 1
    for _ in range(5):
        actual = await read_next_count(dut)
    assert actual == 5, f"Expected 5, found {actual}"

    await FallingEdge(dut.clk)
    dut.rst.value = 1
    actual = await read_next_count(dut)
    assert actual ==0, f"Expected 0, found {actual}"


