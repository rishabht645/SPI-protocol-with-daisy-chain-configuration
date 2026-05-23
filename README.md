# SPI Daisy Chain Interface with 2 Slaves

A hardware implementation of the SPI protocol using a daisy-chain configuration with two SPI slave devices, written in Verilog. The design includes a fully functional SPI master, two chained SPI slaves, and finite state machine (FSM) based data transmission and reception logic.

---

## Table of Contents

- [Open Source Tools Used](#open-source-tools-used)
- [SPI Daisy Chain Architecture](#spi-daisy-chain-architecture)
- [Design Overview](#design-overview)
- [Waveform Generation](#waveform-generation)
- [RTL Schematic](#rtl-schematic)
- [FPGA Layout](#fpga-layout)
- [Running the Project](#running-the-project)

---

## Open Source Tools Used

- [Yosys](https://github.com/YosysHQ/yosys) : Verilog synthesis and netlist generation
- [netlistsvg](https://github.com/nturley/netlistsvg) : renders Yosys netlist as a visual SVG schematic
- [nextpnr](https://github.com/YosysHQ/nextpnr) : FPGA placement and routing with an interactive GUI
- [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build) : bundles all required FPGA tools in a single suite
- [Icarus Verilog](https://github.com/steveicarus/iverilog) : Verilog compilation and simulation
- [GTKWave](https://github.com/gtkwave/gtkwave) : waveform visualization and analysis

---

## SPI Daisy Chain Architecture

<!-- Add SPI Daisy Chain block diagram here -->

<p align="center">

<!-- Add image here -->

</p>

The design implements a daisy-chain SPI communication architecture consisting of:

- One SPI Master
- Two SPI Slave devices connected serially
- Shared Chip Select (CS)
- Shared SPI Clock (SCLK)

The master transmits serial data to Slave 1, whose output is connected directly to Slave 2. Slave 2 then returns data back to the master through its serial output line.

Data flow:

```text
MASTER → SLAVE 1 → SLAVE 2 → MASTER
```

All devices share the same chip select and clock signals, allowing synchronized communication across the chain.

---

## Design Overview

The system clock runs at four times the SPI clock frequency:

```text
System Clock = 4 × SPI Clock
```

The SPI clock (`sclk`) is generated inside the SPI master using clock division logic.

The top module `daisy_c_top` connects all modules and controls communication between devices.

The SPI master implements an FSM with the following states:

- `SAMPLE` — waits for `newd` signal and begins transmission
- `SEND` — serially transmits outgoing data bit-by-bit
- `WAIT` — creates delay cycles before reception
- `SYNC1`
- `SYNC2`
- `COLLECT` — receives incoming serial data from the slave chain

The first slave (`spi_slave_1`) performs:

- Serial data collection
- Data buffering
- Data retransmission

The second slave (`spi_slave_2`) performs:

- Delayed reception to maintain chain synchronization
- Serial data collection
- Data retransmission back to master

Communication is performed using 8-bit frames transmitted serially.

---

## Waveform Generation

<p align="center">

<!-- Add GTKWave screenshot here -->

</p>

The waveform was generated using [GTKWave](https://github.com/gtkwave/gtkwave). The generated signals allow observation of:

- SPI clock generation
- Chip select timing
- Serial data transmission
- Data propagation through both slave devices
- Data reception at the master

---

## RTL Schematic

<p align="center">

<!-- Add RTL schematic image here -->

</p>

The RTL schematic was generated using [Yosys](https://github.com/YosysHQ/yosys) and [netlistsvg](https://github.com/nturley/netlistsvg).

The synthesized design shows:

- FSM state registers
- Clock divider logic
- Shift registers
- Counters
- Multiplexers
- SPI routing connections

---

## FPGA Layout

<p align="center">

<!-- Add FPGA placement screenshot here -->

</p>

The design was synthesized and placed on an FPGA fabric using [nextpnr](https://github.com/YosysHQ/nextpnr).

The generated layout visualizes:

- LUT placement
- Flip-flop placement
- Routing paths
- Resource utilization

---

## Running the Project

### Prerequisites

### 1. Install OSS CAD Suite

Download the appropriate archive from the releases page:

https://github.com/YosysHQ/oss-cad-suite-build/releases/latest

Extract it and configure the environment:

```bash
source ~/Downloads/oss-cad-suite/environment
```

Remove macOS quarantine if necessary:

```bash
sudo xattr -rd com.apple.quarantine ~/Downloads/oss-cad-suite
```

---

### 2. Install Icarus Verilog

```bash
brew install icarus-verilog
```

---

### 3. Install GTKWave

```bash
brew install --cask gtkwave
```

---

### 4. Install Node.js

Download the LTS version from:

https://nodejs.org

---

### 5. Install netlistsvg

```bash
sudo npm install -g netlistsvg
```

---

## Run Simulation

Compile using Icarus Verilog:

```bash
iverilog -o sim.out spi_daisy_chain_2slave.v
vvp sim.out
```

View generated waveforms:

```bash
gtkwave dump.vcd
```

---

## Generate RTL Schematic

```bash
source ~/Downloads/oss-cad-suite/environment

yosys -p "read_verilog spi_daisy_chain_2slave.v; hierarchy -top daisy_c_top; proc; write_json spi_daisy_chain.json"

netlistsvg spi_daisy_chain.json -o spi_daisy_chain.svg

open spi_daisy_chain.svg
```

---

## Run FPGA Placement and Routing

```bash
source ~/Downloads/oss-cad-suite/environment

yosys -p "synth_ice40 -top daisy_c_top -json spi_daisy_chain.json" spi_daisy_chain_2slave.v

nextpnr-ice40 --hx8k --json spi_daisy_chain.json --pcf-allow-unconstrained --gui
```

Then in the nextpnr GUI console, click:

```text
PACK → PLACE → ROUTE
```

<p align="center">

<!-- Add nextpnr GUI screenshot here -->

</p>

---

## File Structure

```text
spi_daisy_chain_2slave/
│
├── spi_daisy_chain_2slave.v
├── testbench.v
├── dump.vcd
├── spi_daisy_chain.json
├── spi_daisy_chain.svg
├── README.md
```

---

## License

MIT License
