# 🧪 UVM-Synchronous-FIFO-Verification

**A complete UVM verification environment for a parameterized synchronous FIFO, with constrained-random stimulus, a reference-model scoreboard, functional coverage, and SystemVerilog assertions. Simulated with QuestaSim.**

---

## 📑 Table of Contents

- [Overview](#-overview)
- [DUT: Synchronous FIFO](#-dut-synchronous-fifo)
- [UVM Testbench Architecture](#-uvm-testbench-architecture)
- [How the Testbench Works](#-how-the-testbench-works)
- [Sequences](#-sequences)
- [Assertions](#-assertions)
- [Coverage](#-coverage)
- [Verification Plan](#-verification-plan)
- [Bug Report](#-bug-report)
- [Repository Structure](#-repository-structure)
- [Getting Started](#-getting-started)
- [Results](#-results)
- [Author](#-author)

---

## 🔍 Overview

This project builds a full UVM environment around a synchronous FIFO that was first verified with a class-based SystemVerilog testbench. The UVM version adds a proper agent/environment structure, multiple targeted sequences, richer constraints, extended covergroups and bound assertions.

**Goals**

- Verify the FIFO against a reference model and assertions
- Reach 100% code coverage, functional coverage and sequential-domain (assertion) coverage
- Find, report and fix RTL bugs, documenting the design before and after

---

## 🧱 DUT: Synchronous FIFO

### Parameters

| Parameter | Default | Description |
|-----------|---------|-------------|
| `FIFO_WIDTH` | 16 | Data width |
| `FIFO_DEPTH` | 8 | Memory depth |

### Ports

| Port | Dir | Description |
|------|-----|-------------|
| `clk` | in | Clock |
| `rst_n` | in | Active-low asynchronous reset |
| `data_in` | in | Write data |
| `wr_en` | in | Write enable (ignored when full) |
| `rd_en` | in | Read enable (ignored when empty) |
| `data_out` | out | Read data |
| `full` | out | Combinational, FIFO is full |
| `almostfull` | out | Combinational, only one more write fits |
| `empty` | out | Combinational, FIFO is empty |
| `almostempty` | out | Combinational, only one more read possible |
| `overflow` | out | Sequential, a write was rejected because the FIFO is full |
| `underflow` | out | Sequential, a read was rejected because the FIFO is empty |
| `wr_ack` | out | Sequential, a write succeeded |

**Behavior notes**

- Writing while full, or reading while empty, does not corrupt the FIFO contents.
- If read and write are both requested while the FIFO is empty, only the write happens. If both are requested while it is full, only the read happens.

---

## 🏗 UVM Testbench Architecture

*Add your diagram here, for example `docs/images/uvm_tb_architecture.png`.*

```markdown
![UVM Testbench](docs/images/uvm_tb_architecture.png)
```

```
                         ┌─────────────────────── top ───────────────────────┐
                         │  clk gen    FIFO_if     DUT (FIFO)   bind: SVA     │
                         └────────────────────────┬───────────────────────────┘
                                                  │ virtual interface
      ┌──────────────────────── test ─────────────┴──────────────────────────┐
      │  ┌──────────────────────────── env ───────────────────────────────┐   │
      │  │  ┌──────────── agent ────────────┐                              │   │
      │  │  │ sequencer ─▶ driver ─▶ DUT    │    ┌────────────┐            │   │
      │  │  │ monitor ──────────────────────┼──▶ │ scoreboard │ (ref model)│   │
      │  │  └───────────────────────────────┘ ─▶ │ coverage   │            │   │
      │  │                                       └────────────┘            │   │
      │  └──────────────────────────────────────────────────────────────────┘   │
      └─────────────────────────────────────────────────────────────────────────┘
```

| Component | Role |
|-----------|------|
| **Top module** | Generates the clock, instantiates the interface and DUT, binds assertions, starts the test with `run_test()` |
| **Interface** | Connects the DUT and the testbench, passed to UVM through the config DB |
| **Sequence item** | Holds the FIFO inputs and outputs, with constrained-random fields |
| **Sequences** | Generate stimulus (see below) |
| **Sequencer / Driver** | Drive items onto the interface |
| **Monitor** | Samples the interface and broadcasts transactions through an analysis port |
| **Scoreboard** | Runs a reference model and compares expected and actual outputs |
| **Coverage collector** | Samples transactions into covergroups |

*Match this table to your final class names.*

---

## ⚙️ How the Testbench Works

1. **Top module:** generates the clock, creates the interface, connects it to the DUT, stores the virtual interface in the config DB and calls `run_test()`.
2. **Driving:** a sequence generates randomized sequence items, the sequencer passes them to the driver, and the driver applies `rst_n`, `wr_en`, `rd_en` and `data_in` to the interface.
3. **Monitoring:** the monitor samples the interface on the sampling edge and writes each observed transaction to its analysis port.
4. **Analysis:** the scoreboard and the coverage collector both subscribe to the monitor. The scoreboard updates its reference model and compares `data_out`, and the coverage collector samples the covergroups.
5. **End of test:** the scoreboard reports the correct and error counts in the report phase.

---

## 🔁 Sequences

The main sequence is split by verification goal:

| Sequence | Purpose |
|----------|---------|
| `reset_sequence` | Applies reset and checks the initial state |
| `write_only_sequence` | Writes only, to fill the FIFO and hit full, almostfull and overflow |
| `read_only_sequence` | Reads only, to drain the FIFO and hit empty, almostempty and underflow |
| `write_read_sequence` | Randomized simultaneous and mixed write/read traffic |

*Edit this list to match your sequences. Add waveform snippets for each sequence in your report.*

**Constraints (in the sequence item)**

- Reset asserted rarely
- `wr_en` high with probability `WR_EN_ON_DIST` (default 70%)
- `rd_en` high with probability `RD_EN_ON_DIST` (default 30%)

---

## ✅ Assertions

Assertions are written for the output flags and internal counters, bound to the DUT in the top module, and guarded by the `SIM` macro (compiled with `+define+SIM`).

| Feature | Assertion |
|---------|-----------|
| Whenever the FIFO is full, `wr_ack` is always 0 | `@(posedge clk) (full \|-> !wr_ack)` |
| *Add your other assertions here* | |

**Ideas to cover:** `empty` and `full` after reset, `almostfull` / `almostempty` consistency with the counter, `overflow` only when a write is requested while full, `underflow` only when a read is requested while empty, counter bounds, `full` and `empty` never high together.

---

## 📈 Coverage

| Type | Target | What is covered |
|------|--------|-----------------|
| **Code coverage** | 100% | Statement, branch, condition, toggle, FSM (as applicable) |
| **Functional coverage** | 100% | Cross of `wr_en`, `rd_en` and each output control signal (`full`, `almostfull`, `empty`, `almostempty`, `overflow`, `underflow`, `wr_ack`) |
| **Sequential-domain coverage** | 100% | Every assertion covered |

---

## 📋 Verification Plan

| ID | Feature | Stimulus | Checked by |
|----|---------|----------|------------|
| 1 | Reset behavior | Assert `rst_n` | Assertion + scoreboard |
| 2 | Write when not full | `write_only_sequence` | Scoreboard + assertion |
| 3 | Read when not empty | `read_only_sequence` | Scoreboard |
| 4 | Full flag and write rejection | Write past depth | Assertion |
| 5 | Empty flag and read rejection | Read past empty | Assertion |
| 6 | Almost full / almost empty | Fill and drain | Assertion |
| 7 | Overflow / underflow | Illegal writes and reads | Assertion |
| 8 | Simultaneous read/write | `write_read_sequence` | Scoreboard |

*Extend this into your full plan. The project requires noting whether each item is checked by the reference model, an assertion, or both.*

---

## 🐞 Bug Report

| # | Description | Detected by | RTL before | RTL after |
|---|-------------|-------------|------------|-----------|
| 1 | *Describe the bug* | *Assertion / scoreboard* | *snippet* | *snippet* |

---

## 📂 Repository Structure

*Adjust to match your files.*

```
.
├── README.md
├── docs/
│   ├── UVM_FIFO_Report.pdf
│   └── images/                 # Architecture diagram, waveforms, coverage screenshots
├── rtl/
│   └── FIFO.sv                 # DUT (with SVA guarded by `ifdef SIM)
├── tb/
│   ├── FIFO_if.sv              # Interface
│   ├── FIFO_pkg.sv             # Sequence item, sequences, driver, monitor, scoreboard, coverage, env, test
│   ├── FIFO_sva.sv             # Assertions (if bound)
│   └── top.sv                  # Top module
├── sim/
│   └── run.do                  # Simulation script
└── reports/
    ├── code_coverage/
    ├── functional_coverage/
    └── assertion_coverage/
```

---

## 🚀 Getting Started

### Prerequisites

- QuestaSim (or ModelSim with UVM support)

### Run

```bash
cd sim
vsim -c -do run.do
```

Example `run.do`:

```tcl
vlib work
vlog -sv +define+SIM +cover -covercells ../rtl/FIFO.sv ../tb/*.sv
vsim -voptargs=+acc -coverage work.top
add wave *
run -all
coverage report -detail -cvg -directive -codeAll
```

*Replace file names and options with the ones in your project.*

---

## 📊 Results

*Fill in after your final run.*

| Metric | Result |
|--------|--------|
| Correct / error count | |
| Code coverage | |
| Functional coverage | |
| Assertion coverage | |

---

## 👤 Author

*Your name* · [GitHub](https://github.com/IslamSayedd)

---

## 📜 License

Add a license of your choice before making the repository public.
