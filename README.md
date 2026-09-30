# Simplified PCIe Endpoint - SystemVerilog

A simplified PCI Express (PCIe) Endpoint Transaction Layer model implemented in SystemVerilog.

This project focuses on understanding and implementing PCIe Transaction Layer concepts through RTL design and simulation.


## Project Overview
The endpoint accepts simplified PCIe Transaction Layer Packets (TLPs), decodes the request, accesses an internal BAR0 register space, and generates Completion with Data (CplD) responses.

The design is intentionally simplified and does not implement the physical layer or a complete PCIe Data Link Layer.

## Architecture

![PCIe Endpoint Architecture](docs/pcie_endpoint_architecture.png)


```text
                 +----------------------+
                 |   PCIe TLP Interface |
                 +----------+-----------+
                            |
                            v
                 +----------------------+
                 |     TLP Parser       |
                 +----------+-----------+
                            |
                 +----------+-----------+
                 |                      |
                 v                      v
          Memory Requests        Config Requests
                 |                      |
                 v                      v
          +-------------+       +---------------+
          |    BAR0     |       | Configuration |
          |   Decoder   |       |     Space     |
          +------+------+       +-------+-------+
                 |                      |
                 v                      |
          +-------------+               |
          | Register    |               |
          |    Bank     |               |
          +------+------+               |
                 |                      |
                 +----------+-----------+
                            |
                            v
                 +----------------------+
                 |   Completion (CplD)  |
                 |      Generator       |
                 +----------+-----------+
                            |
                            v
                 +----------------------+
                 |     TX TLP Interface |
                 +----------------------+

```

## Supported Transactions

- Memory Write (MWr)
- Memory Read (MRd)
- Configuration Read
- Configuration Write
- Completion with Data (CplD)
- Unsupported TLP Detection


## Project Scope

### Implemented

- 128-bit abstract TLP interface
- 3-DWORD Memory Request TLPs
- TLP header parsing 
- Memory Read / Write handling
- BAR0 address decoding
- Internal register bank
- Configuration space
- Completion with Data generation
- Requester ID preservation
- Tag preservation
- Transaction-level verification
- GTKWave waveform verification
- SystemVerilog Assertions (SVA)
- Functional coverage
- Coverage-driven verification
- UVM-based verification

### Not Implemented

- PCIe Physical Layer
- SerDes
- LTSSM
- 8b/10b or 128b/130b encoding
- Complete Data Link Layer
- DLLPs
- CRC
- Replay mechanism
- DMA
- MSI / MSI-X
- 64-bit BARs
- Multiple BARs
- Multiple outstanding Memory Reads
- Completion splitting
- Advanced error recovery


## TLP Interface

The internal endpoint interface uses a 128-bit TLP bus.

```text
tlp_data[127:96]  → DW0
tlp_data[95:64]   → DW1
tlp_data[63:32]   → DW2
tlp_data[31:0]    → DW3
```

### Main Interface

```systemverilog
clk
rst_n

rx_valid
rx_ready
rx_tlp[127:0]

tx_valid
tx_ready
tx_tlp[127:0]
```

## BAR0

BAR0 is a 4 KB memory region.

```text
Base Address : 0x80000000
End Address  : 0x80000FFF
Size         : 4 KB
```

### Register Map

| Offset | Register | Access |
|--------|----------|--------|
| 0x00 | CONTROL | R/W |
| 0x04 | STATUS | RO |
| 0x08 | DATA | R/W |
| 0x0C | VERSION | RO |

## Example Transaction

### Memory Write

```text
Address = 0x80000008
Data    = 0xDEADBEEF
```

The write reaches the BAR0 register bank and stores:

```text
DATA = 0xDEADBEEF
```

### Memory Read

```text
Address = 0x80000008
Tag     = 0x05
```

The endpoint returns a CplD containing:

```text
0xDEADBEEF
```

## Configuration Space

Example device identification:

```text
Vendor ID = 0x1234
Device ID = 0x5678
```

Configuration Read and Configuration Write transactions are supported in the simplified model.


## RTL Structure 

```text
rtl/
├── pcie_tlp_parser.sv
├── pcie_bar0_decode.sv
├── pcie_bar_reg_integration.sv
├── pcie_reg_bank.sv
├── pcie_config_space.sv
├── pcie_cpld_generator.sv
├── pcie_tlp_mem_write.sv
├── pcie_tlp_mem_read.sv
├── pcie_tlp_mem_access.sv
├── pcie_tlp_cfg_read.sv
├── pcie_tlp_cfg_write.sv
├── pcie_endpoint_transaction.sv
└── pcie_endpoint_top.sv
```

## Verification Structure

```text
tb/
├── tb_pcie_tlp_parser.sv
├── tb_pcie_bar0_decode.sv
├── tb_pcie_bar_reg_integration.sv
├── tb_pcie_reg_bank.sv
├── tb_pcie_cpld_generator.sv
├── tb_pcie_config_space.sv
├── tb_pcie_tlp_mem_write.sv
├── tb_pcie_tlp_mem_read.sv
├── tb_pcie_tlp_mem_access.sv
├── tb_pcie_tlp_cfg_read.sv
├── tb_pcie_tlp_cfg_write.sv
├── tb_pcie_endpoint_transaction.sv
├── tb_pcie_endpoint_top.sv
├── sva/
│   ├── pcie_endpoint_assertions.sv
│   ├── tb_pcie_sva_regression.sv
│   └── tb_pcie_sva_bug.sv
├── coverage/
│   ├── pcie_endpoint_coverage.sv
│   └── pcie_scenario_coverage.sv
└── uvm/
    ├── pcie_transaction.sv
    ├── pcie_sequence.sv
    ├── pcie_if.sv
    ├── pcie_driver.sv
    ├── pcie_monitor.sv
    ├── pcie_scoreboard.sv
    ├── pcie_sequencer.sv
    ├── pcie_agent.sv
    ├── pcie_env.sv
    ├── pcie_test.sv
    └── tb_pcie_uvm.sv
```

## Verification

The project contains dedicated SystemVerilog testbenches for the major RTL blocks.

Verified functionality includes:

- TLP parsing
- BAR0 address decoding
- Register read/write
- BAR0 + register integration
- Memory Write
- Memory Read
- CplD generation
- Configuration Space
- Configuration Read
- Configuration Write
- End-to-end endpoint transaction flow

### End-to-End Flow

```text
Memory Write
     ↓
TLP Parser
     ↓
BAR0 Decode
     ↓
Register Bank
     ↓
Memory Read
     ↓
BAR0 Decode
     ↓
Register Bank
     ↓
CplD Generator
     ↓
TX TLP
```


## Simulation

The project has been developed and verified using:

- SystemVerilog
- Icarus Verilog
- Questa 2025.2
- GTKWave
- Verible Formatter

Example compilation:

```bash
iverilog -g2012 -o endpoint_top_sim \
rtl/*.sv \
tb/tb_pcie_endpoint_top.sv
```

Run:

```bash
vvp endpoint_top_sim
```

## Waveform Verification

GTKWave is used to inspect endpoint transaction timing.

The waveform verifies:

- RX TLP activity
- TX TLP activity
- Memory Write request
- Memory Read request
- Completion generation
- Data propagation

Waveform file:

```text
waves/endpoint_top.vcd
```

Open with:

```bash
gtkwave waves/endpoint_top.vcd
```

## Advanced Verification

The endpoint was further verified using SystemVerilog Assertions (SVA), functional coverage, coverage-driven scenarios, and UVM.

### SystemVerilog Assertions

Five assertions were implemented to verify:

- Valid Memory Write enable conditions
- Unsupported TLP does not generate a Completion
- Completion generation drives `tx_valid`
- Memory Read CplD contains the expected data
- Configuration Read CplD contains the expected data

SVA regression result:

```text
Errors   : 0
Warnings : 0
```
A deliberate bug-injection test was also performed to confirm that the unsupported-TLP assertion detects an incorrectly generated Completion.

### Functional Coverage

Because the available Questa Starter license does not support the `svverification` feature required for SystemVerilog covergroups, deterministic counter-based functional coverage was implemented.

Coverage included:

- Memory Write
- Memory Read
- Configuration Read
- Configuration Write
- Unsupported TLP
- BAR0 hit / miss
- Register offsets
- Byte Enable scenarios
- Memory Read tag ranges

Result:

```text
Covered Bins       : 17/17
Functional Coverage: 100%
```

### Coverage-Driven Scenarios

Five major transaction scenarios were covered:

- Memory Write → BAR0 → Register
- Memory Read → BAR0 → CplD
- Config Write → Configuration Register
- Config Read → CplD
- Unsupported TLP → No CplD

Result:

```text
Covered Scenarios : 5/5
Scenario Coverage : 100%
```
### UVM Verification

A SystemVerilog UVM environment was implemented for end-to-end verification.

The UVM environment consists of:

```text
Sequence
    ↓
Sequencer
    ↓
Driver
    ↓
DUT
    ↓
Monitor
    ↓
Scoreboard
```

The UVM test verifies:

- Memory Write
- Memory Read
- Memory Read CplD data
- Configuration Write
- Configuration Read
- Configuration Read CplD data
- Unsupported TLP handling

The scoreboard performs end-to-end checking of expected and observed transaction data.

### UVM Negative / Error Testing

A deliberate error-injection test was performed by forcing an unexpected Completion for an Unsupported TLP.

The UVM scoreboard correctly detected the injected error:

FAIL: Unsupported TLP generated an unexpected CplD

The error injection was then removed and the clean regression was rerun successfully.

Final UVM regression:

- Memory Write: PASS
- Memory Read + CplD: PASS
- Configuration Write: PASS
- Configuration Read + CplD: PASS
- Unsupported TLP → No CplD: PASS
- Negative Error Detection: PASS

UVM_ERROR   : 0
UVM_FATAL   : 0
UVM_WARNING : 0

## Learning Objectives

This project was developed to build practical understanding of:

- PCIe TLP structure
- PCIe Memory Transactions
- Configuration Transactions
- BAR address decoding
- Register-mapped interfaces
- Completion generation
- RTL modular design
- SystemVerilog verification
- SystemVerilog Assertions (SVA)
- Functional coverage
- Coverage-driven verification
- UVM-based verification
- Waveform-based debugging
- Negative and error-path verification

## Future Improvements

Possible future extensions include:

- Byte Enable handling
- Unsupported Request Completion
- Multiple outstanding Memory Reads
- 64-bit addressing
- Additional BARs
- More complete Configuration Space

## 📄 License

This project is licensed under the MIT License.

© 2026 Asim Khan (asim-asic)

**Project Status: PCIe Endpoint v1.0 — RTL, Simulation, SVA, functional coverage, coverage-driven scenarios, and UVM verification completed.**
