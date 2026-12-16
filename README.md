# VLSI Group E Vending Machine

A three-product, synchronous Verilog vending-machine controller for the Terasic DE2-115 FPGA board, with a separate Tiny Tapeout SKY130 digital wrapper around the same core. The DE2-115 build adds debounced controls, six active 7-segment digits (two blank), LEDs, and a character LCD. The Tiny Tapeout wrapper provides a compact digital interface; it does **not** directly drive the DE2-115 LCD or its seven-segment display.

## Status and evidence

- Quartus Prime Lite 25.1std.0.1129: full compilation succeeded for EP4CE115F29C7; 57 warnings remained in the last run, including unconstrained external I/O paths and I/O assignment warnings. Review the generated reports before relying on timing closure.
- On 16 December 2026, Quartus Programmer reported `Configuration succeeded` for USB-Blaster device `EP4CE115F29@1`, JTAG ID `020F70DD`. This is volatile JTAG configuration. Visual and functional board confirmation has not yet been recorded.
- Questa 2025.2: a self-checking core test passed for purchase, change, promo lock, cancel/refund, insufficient balance, restock, overflow, timeout, invalid denomination and sold-out cases. Tests are not exhaustive; board peripherals and Tiny Tapeout physical implementation remain to be verified.
- Tiny Tapeout SKY130: template and wrapper prepared. **GDS generation, precheck, gate-level simulation, shuttle submission, acceptance and fabrication have not yet been verified.** The 2x2 tile allocation is provisional, not a confirmed fit.

## Products and transaction rules

All amounts use Rp1,000 units. Product A (biscuit) costs 3, B (tea) 4, C (chocolate) 5; promo reduces the selected price by 1. Each starts with stock 5. Accepted denominations are 1, 2 and 5; 3 is invalid. Balance is capped at 15, rejecting an overflowing deposit. Promo is latched when the first deposit is accepted. Successful purchase decrements the selected stock once, indicates the product, and returns surplus. Cancel or 30 seconds without activity returns the outstanding balance. A service switch is accepted while idle; the buy button restocks all products in service mode. Reset resets stock and clears balance: it is for demonstrations, not a refund mechanism.

All currency, vending and change are digital simulations: no coin acceptor, physical dispenser or real refund device is included. The FPGA's LED simulates product release; an external circuit is required for any physical actuator.

## DE2-115 interface

| Control | Function |
|---|---|
| KEY0 | Active-low reset |
| KEY1 | Insert one denomination |
| KEY2 | Buy; restock in service mode |
| KEY3 | Cancel and return balance |
| SW1:SW0 | 00=A, 01=B, 10=C, 11 invalid |
| SW3:SW2 | 00=1, 01=2, 10=5, 11 invalid, in thousands of rupiah |
| SW4 | Happy Hour, latched on first insert |
| SW5 | Service request in idle; switch off to exit |

HEX1:0 show balance, HEX3:2 selected price or return amount, HEX5:4 stock of selected product, HEX7:6 are blank; monetary numbers are in thousands of rupiah. LEDR0–2 indicate out-of-stock A–C, LEDR3 error; LEDG0–2 indicate product dispense, LEDG3 promo, LEDG4 service. LCD is 16x2 and shows the complete product name, effective price and stock. The balance is on HEX1:0; transaction status appears on the LCD. Press and release keys once; button inputs are debounced. LCD update is sequential, so it may take a moment to refresh. FPGA pin assignments assume DE2-115 default 2.5 V JP6/JP7 settings. Check actual jumper settings against the Terasic manual before changing I/O standards.

Suggested demo: set SW1:0=01 and SW3:2=10; press KEY1 to insert 5; press KEY2 to buy tea for 4. Observe LEDG1, then return of 1 on HEX3:2. LEDG indicates a simulated dispense, not actual physical stock movement.

## Tiny Tapeout digital pinout

The wrapper expects a 1 MHz external `clk`. Commands are one-clock pulses; an external controller must synchronize and debounce mechanical inputs. `rst_n` is active low, `ena` gates commands. Currency uses the same thousand-rupiah units as FPGA.

| Pins | Direction | Meaning |
|---|---|---|
| ui[1:0] | in | product selector |
| ui[3:2] | in | denomination selector |
| ui[4], ui[5] | in | promo, service |
| ui[6], ui[7] | in | insert, buy pulses |
| uio[0] | in | cancel pulse |
| uo[3:0] | out | balance; return amount in RETURN state |
| uo[4] | out | dispense-state indication |
| uo[7:5] | out | state: idle 0, payment 1, dispense 2, return 3, error 4, service 5 |
| uio[1] | out | locked promo |
| uio[3:2] | out | last dispensed product code |
| uio[7:4] | out | error: 11 invalid choice, 12 insufficient, 13 sold out, 14 invalid amount, 15 overflow |

## Files and reproducibility

- `src/vending_core.v`: common synchronous transaction FSM.
- `src/project.v`: Tiny Tapeout wrapper.
- `fpga/de2_vending.v`: DE2-115 interface, LCD and debounce.
- `fpga/de2_vending.qpf`, `.qsf`, `.sdc`: Quartus project and pin/timing constraints.
- `fpga/tb_vending.v`: self-checking accelerated core simulation.
- `info.yaml`, `test/`, `.github/workflows/`, `docs/info.md`: Tiny Tapeout template metadata, tests and workflows.

Open `fpga/de2_vending.qpf` in Quartus; run full compile, inspect warnings and timing, then use Programmer with USB-Blaster, JTAG and `fpga/output_files/de2_vending.sof`. This SOF is regenerated by the build and is not normally committed. For local Questa simulation, compile `src/vending_core.v` and `fpga/tb_vending.v` and run `tb_vending` with a valid Questa Starter license. `CLOCK_HZ=20` in that test accelerates simulated time.

For Tiny Tapeout, run the repository test, GDS and precheck workflows, review timing/area/lint/DRC/LVS and gate-level results, verify that the chosen tile and pinout satisfy the current SKY shuttle, and submit through the [Tiny Tapeout portal](https://app.tinytapeout.com/) only after all required checks pass. A GitHub upload, passing RTL simulation, and FPGA programming are not evidence of physical tapeout or fabrication. Shuttle eligibility, fees, deadlines and any final acceptance are controlled by Tiny Tapeout.

## Sources

- [Tiny Tapeout SKY Verilog template](https://github.com/TinyTapeout/ttsky-verilog-template)
- [Terasic DE2-115 manual](https://www.terasic.com.tw/wiki/images/f/f2/DE2_115_manual.pdf)
- [Tiny Tapeout documentation](https://tinytapeout.com/)

Project attribution: VLSI Group E. Individual names, institutional affiliation and final author details should be verified by the team before external submission.
