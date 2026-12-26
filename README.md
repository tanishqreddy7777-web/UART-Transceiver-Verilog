# UART Transceiver Design and Implementation using Verilog HDL

## Project Overview

A parameterized, full-duplex Universal Asynchronous Receiver Transmitter (UART) designed using Verilog HDL and implemented using AMD Vivado.

The project covers RTL design, functional verification, synthesis, resource utilization analysis, placement and routing, and internal static timing analysis.

## Specifications

| Parameter | Specification |
|---|---|
| System Clock | 100 MHz |
| Baud Rate | 9600 bps |
| Data Width | 8 bits |
| Start Bit | 1 |
| Stop Bit | 1 |
| Parity | None |
| Frame Format | 8N1 |
| HDL | Verilog |
| Software | AMD Vivado 2026.2 |
| FPGA Target | Zynq UltraScale+ XCZU3EG |

## Key Features

- Parameterized baud rate generator
- FSM-based UART transmitter and receiver
- Parallel-to-serial and serial-to-parallel data conversion
- Least significant bit (LSB) first transmission
- Mid-bit sampling for reliable reception
- Two-stage receiver input synchronization
- Framing error detection
- Transmitter and receiver busy signals
- Self-checking functional verification
- UART loopback testing

## Architecture

```mermaid
flowchart LR
    D["8-bit TX Data"] --> TX["UART Transmitter"]
    BG["Baud Rate Generator"] --> TX
    TX --> T["Serial TX"]
    R["Serial RX"] --> RX["UART Receiver"]
    RX --> O["8-bit RX Data"]
    CLK["100 MHz Clock"] --> BG
    CLK --> TX
    CLK --> RX
```

## RTL Modules

| Module | Function |
|---|---|
| baud_generator.v | Generates baud timing pulses |
| uart_tx.v | Converts parallel data into serial UART frames |
| uart_rx.v | Receives and reconstructs serial data |
| uart_top.v | Integrates transmitter and receiver |

## Functional Verification

Individual testbenches were developed for the baud generator, transmitter, receiver and integrated UART system.

The integrated loopback simulation successfully verified the following data patterns:

| Transmitted Data (Hex) | Received Data (Hex) | Result |
|---|---|---|
| 41 | 41 | PASS |
| 42 | 42 | PASS |
| 55 | 55 | PASS |
| 00 | 00 | PASS |
| FF | FF | PASS |

All five loopback tests passed with zero reported errors.

## Synthesis Results

| FPGA Resource | Utilization |
|---|---:|
| LUTs | 77 |
| Flip-Flops | 68 |
| Block RAM | 0 |
| DSP Blocks | 0 |
| I/O Bits | 25 |

## Post-Implementation Timing Results

| Timing Parameter | Result |
|---|---:|
| Target Clock Frequency | 100 MHz |
| Clock Period | 10 ns |
| Worst Negative Slack (WNS) | +8.335 ns |
| Total Negative Slack (TNS) | 0 ns |
| Worst Hold Slack (WHS) | +0.048 ns |
| Total Hold Slack (THS) | 0 ns |
| Failing Timing Endpoints | 0 |

All specified timing constraints were satisfied after placement and routing.

## Repository Structure

```text
UART-Transceiver-Verilog/
├── RTL/
│   ├── baud_generator.v
│   ├── uart_tx.v
│   ├── uart_rx.v
│   └── uart_top.v
├── TEST BENCH/
│   ├── tb_baud_generator.v
│   ├── tb_uart_tx.v
│   ├── tb_uart_rx.v
│   └── tb_uart_top.v
├── CONSTRAINTS/
│   └── uart_constraints.xdc
├── RESULTS/
│   ├── uart_top_utilization_synth.rpt
│   ├── uart_top_utilization_placed.rpt
│   ├── uart_top_timing_summary_routed.rpt
│   └── uart_top_route_status.rpt
└── README.md
```

## How to Run

1. Create an RTL project in AMD Vivado.
2. Select the FPGA part xczu3eg-sbva484-1-e.
3. Add the Verilog files from the RTL folder.
4. Set uart_top as the design top module.
5. Add the testbench files as simulation sources.
6. Set tb_uart_top as the simulation top module.
7. Run behavioral simulation and verify the loopback results.
8. Add the XDC clock constraint.
9. Run synthesis and implementation.
10. Review resource utilization and timing reports.

## Project Scope

The design has been verified through behavioral simulation and Vivado synthesis and implementation. Physical FPGA board testing, board-specific pin assignments and external I/O timing verification are future work.

## Skills Demonstrated

- Verilog HDL
- RTL Design
- Finite State Machines
- UART Protocol
- Digital Logic Design
- Functional Verification
- FPGA Synthesis
- Static Timing Analysis
- Placement and Routing

## Author

Tanishq
