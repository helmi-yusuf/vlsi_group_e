import cocotb
from cocotb.clock import Clock
from cocotb.triggers import Timer

@cocotb.test()
async def insert_and_cancel(dut):
    cocotb.start_soon(Clock(dut.clk, 20, unit="ns").start())
    dut.ena.value=1; dut.rst_n.value=0; dut.ui_in.value=0; dut.uio_in.value=0
    await Timer(100, unit="ns")
    dut.rst_n.value=1
    await Timer(80, unit="ns")
    # insert Rp 5,000 (denomination 10) for product A
    dut.ui_in.value=0x48
    await Timer(20, unit="ns")
    dut.ui_in.value=0x08
    await Timer(40, unit="ns")
    assert int(dut.uo_out.value) & 15 == 5
    dut.uio_in.value=1
    await Timer(20, unit="ns")
    dut.uio_in.value=0
    await Timer(40, unit="ns")
    assert (int(dut.uo_out.value) >> 5) == 3
    assert int(dut.uo_out.value) & 15 == 5
