# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles

async def do_op(dut, opcode, b):
    dut.ui_in.value = b
    dut.uio_in.value = opcode | (1 << 4)   
    await ClockCycles(dut.clk, 2)
    dut.uio_in.value = opcode              
    await ClockCycles(dut.clk, 2)

@cocotb.test()
async def test_project(dut):
    dut._log.info("Start")

    clock = Clock(dut.clk, 10, unit="us")
    cocotb.start_soon(clock.start())

    dut._log.info("Reset")
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1

    dut._log.info("Test ALU behavior")

    await do_op(dut, 0b1111, 5)
    assert dut.uo_out.value == 5

    await do_op(dut, 0b0000, 3)
    assert dut.uo_out.value == 8

    dut.ui_in.value = 10
    dut.uio_in.value = (1 << 4) | 0b0000
    await ClockCycles(dut.clk, 10)
    assert dut.uo_out.value == 18
    dut.uio_in.value = 0
    await ClockCycles(dut.clk, 2)

    await do_op(dut, 0b0001, 18)
    assert dut.uo_out.value == 0

    dut.uio_in.value = 0b1110
    await ClockCycles(dut.clk, 1)
    assert (int(dut.uio_out.value) >> 7) & 1 == 1

    await do_op(dut, 0b1111, 200)
    assert dut.uo_out.value == 200
    dut.ui_in.value = 100
    dut.uio_in.value = 0b0000
    await ClockCycles(dut.clk, 1)
    assert (int(dut.uio_out.value) >> 6) & 1 == 1

    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 3)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 1)
    assert dut.uo_out.value == 0
