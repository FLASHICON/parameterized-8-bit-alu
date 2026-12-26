import random
import cocotb
from cocotb.triggers import Timer

@cocotb.test()
async def alu_test(dut):
    random.seed(1)
    total = 0
    failed = 0
    corners = [0x00, 0xFF, 0x01, 0x7F, 0x80, 0x55, 0xAA, 0x0F]

    async def check(a, b, op):
        nonlocal total, failed

        dut.a.value = a
        dut.b.value = b
        dut.op.value = op
        await Timer(10, units="ns")

        sa = a if a < 128 else a - 256
        sb = b if b < 128 else b - 256

        result = 0
        carry = 0
        overflow = 0

        if op == 0:
            result = (a + b) & 255
            carry = int(a + b > 255)
            overflow = int(not -128 <= sa + sb <= 127)
        elif op == 1:
            result = (a - b) & 255
            carry = int(a < b)
            overflow = int(not -128 <= sa - sb <= 127)
        elif op == 2:
            result = a & b
        elif op == 3:
            result = a | b
        elif op == 4:
            result = a ^ b
        elif op == 5:
            result = (a << (b % 8)) & 255
        elif op == 6:
            result = a >> (b % 8)
        elif op == 7:
            result = int(a == b)
        elif op == 8:
            result = int(a > b)
        elif op == 9:
            result = int(a < b)

        zero = int(result == 0)

        actual = (
            int(dut.result.value),
            int(dut.zero.value),
            int(dut.carry.value),
            int(dut.overflow.value)
        )
        expected = (result, zero, carry, overflow)

        total += 1
        if actual != expected:
            failed += 1
            dut._log.error(
                f"FAIL op={op} a={a:02X} b={b:02X} "
                f"got={actual} expected={expected}"
            )

    for op in range(10):
        for a in corners:
            for b in corners:
                await check(a, b, op)

    for shift in range(8):
        await check(0xB5, shift, 5)
        await check(0xB5, shift, 6)

    for op in range(10, 16):
        await check(0xA5, 0x3C, op)

    for _ in range(1000):
        await check(random.randrange(256), random.randrange(256),
                    random.randrange(10))

    dut._log.info(
        f"TOTAL={total} PASSED={total-failed} FAILED={failed}"
    )
    assert failed == 0, "ALU TEST FAILED"
