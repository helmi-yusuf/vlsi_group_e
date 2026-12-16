# How it works

VLSI Group E Vending Machine is a synchronous three-product controller. The core accepts one-clock insert, buy and cancel events, tracks balance and stock, locks an optional discount when a transaction starts, and simulates dispense and change. Currency is expressed in units of 1,000 rupiah. Product A costs 3, B costs 4 and C costs 5; a promotional transaction subtracts 1. Accepted input denominations are 1, 2 and 5; the maximum balance is 15. Each product initially has stock 5.

# How to test

Provide a 1 MHz clock and active-low reset. Set `ui[1:0]` to the product (0–2), `ui[3:2]` to denomination (0=1, 1=2, 2=5), then pulse `ui[6]` for one clock. Pulse `ui[7]` to buy or `uio[0]` to cancel. Read balance or change on `uo[3:0]` and FSM state on `uo[7:5]`. During dispense, `uo[4]` is high and `uio[3:2]` identifies the product. Error code is at `uio[7:4]`. Inputs must be synchronized and debounced externally.

In idle, `ui[5]` enters service mode; pulsing buy refills all stock to five. Deassert service to exit. `ui[4]` enables the discount, captured on the first accepted deposit. A 30-second inactivity timer refunds the full balance. Reset clears outstanding balance and resets stock; it is a demonstration reset, not a refund.

# External hardware

The Tiny Tapeout version exposes digital signals and does not directly connect to the DE2-115 LCD, seven-segment displays, real money acceptor, or actuator. External control and display circuitry are required. The selected 2x2 tile size is provisional until the GDS and precheck workflows pass.
