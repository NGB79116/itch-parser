# NASDAQ ITCH 5.0 Parser — SystemVerilog / UVM

A synthesizable FPGA hardware parser for the [NASDAQ ITCH 5.0](https://www.nasdaqtrader.com/content/technicalsupport/specifications/dataproducts/NQTVITCHspecification.pdf) market data protocol, verified with a UVM testbench.

The parser accepts a raw byte stream and outputs a fully decoded, structured record for each recognized message type — one message per transaction, in hardware, at line rate.

---

## What is ITCH 5.0?

NASDAQ ITCH 5.0 is a binary protocol that NASDAQ uses to broadcast real-time order book events to market participants. Data arrives as a continuous byte stream. The first byte of each message is a **type code** that identifies the message and its total length. The remaining bytes are fixed-layout payload fields (order reference numbers, stock symbols, prices, share quantities, etc.).

This project parses four message types:

| Type code | Message | Length |
|-----------|---------|--------|
| `0x41` ('A') | Add Order | 36 bytes |
| `0x44` ('D') | Delete Order | 19 bytes |
| `0x58` ('X') | Cancel Order | 23 bytes |
| `0x50` ('P') | Trade | 48 bytes |

---

## Prerequisites

| Tool | Version | Notes |
|------|---------|-------|
| ModelSim Intel FPGA Starter Edition | 2020.1 | Free download from Intel/Altera |
| OS | Windows 10/11 | Script uses Windows paths |

ModelSim must be on your `PATH`, or use the full path to `vsim.exe` as shown below.

The UVM 1.2 source (`uvm_pkg.sv`) ships with the ModelSim Intel FPGA Edition install and is expected at:
```
C:\intelFPGA\20.1\modelsim_ase\verilog_src\uvm-1.2\
```

---

## Repository Structure

```
itch_parser/
├── rtl/                          # Synthesizable hardware
│   ├── itch_pkg.sv               # Shared types, constants, message struct
│   └── itch_parser_top.sv        # FSM byte-stream parser (the DUT)
│
├── tb/                           # UVM testbench (simulation only)
│   ├── itch_tb_pkg.sv            # Package wrapping all TB classes
│   ├── itch_if.sv                # SystemVerilog interface (DUT ↔ TB)
│   ├── itch_seq_item.sv          # Transaction object (one ITCH message)
│   ├── itch_driver.sv            # Drives bytes onto the DUT
│   ├── itch_monitor.sv           # Observes DUT output
│   ├── agents/
│   │   ├── itch_sequencer.sv     # Routes transactions to driver
│   │   └── itch_agent.sv         # Bundles sequencer + driver + monitor
│   ├── env/
│   │   ├── itch_scoreboard.sv    # Compares expected vs. actual output
│   │   └── itch_env.sv           # Bundles agent + scoreboard
│   ├── sequences/
│   │   └── itch_rand_seq.sv      # Random stimulus generator (50 messages)
│   └── tests/
│       ├── itch_base_test.sv     # Directed test (4 hand-crafted messages)
│       ├── itch_rand_test.sv     # Random test
│       └── tb_top.sv             # Simulation top module
│
└── sim/
    ├── run_itch.do               # ModelSim compile + run script
    └── uvm_dpi.dll               # UVM C runtime for ModelSim on Windows
```

---

## How to Run

Open a command prompt, navigate to the `sim` directory, and launch ModelSim in batch mode:

```bat
cd sim
"C:\intelFPGA\20.1\modelsim_ase\win32aloem\vsim.exe" -c -do run_itch.do
```

### Run the random test instead

```bat
"C:\intelFPGA\20.1\modelsim_ase\win32aloem\vsim.exe" -c -do "set TEST_NAME itch_rand_test; do run_itch.do"
```

### Open in the ModelSim GUI (with waveforms)

```bat
"C:\intelFPGA\20.1\modelsim_ase\win32aloem\vsim.exe" -do run_itch.do
```

Remove the `-c` flag to keep the GUI open after the run completes.

---

## Expected Output

A passing directed test (`itch_base_test`) looks like this:

```
# ** Note: SCOREBOARD: PASS ADD ORDER ref=0xdeadbeef12345678 price=1500000 shares=1000
# ** Note: SCOREBOARD: PASS DELETE ORDER ref=0xcafebabedeadc0de
# ** Note: SCOREBOARD: PASS CANCEL ORDER ref=0x1122334455667788 cancelled=500
# ** Note: SCOREBOARD: PASS TRADE ref=0xaabbccddeeff0011 price=2500000 match=0xfeedfacecafed00d

# ** Note: SCOREBOARD:
# ============================================
#   SCOREBOARD SUMMARY: 4 PASSED / 0 FAILED
# ============================================
```

Any field mismatch is reported as a `** Error` with the expected and actual values side by side.

---

## Architecture

### Hardware (RTL)

`itch_parser_top` implements a 3-state Mealy FSM:

```
        in_valid & known type                   byte_cnt == msg_len-1
ST_IDLE ──────────────────────► ST_PAYLOAD ─────────────────────────► ST_OUTPUT
   ▲                                                                        │
   └────────────────────────────────────────────────────────────────────────┘
                                                              (one-cycle out_valid pulse)
```

- **ST_IDLE** — waits for `in_valid`. Decodes the type byte to determine message length. Ignores unknown types.
- **ST_PAYLOAD** — accumulates incoming bytes into a 48-byte buffer, one per clock cycle.
- **ST_OUTPUT** — pulses `out_valid` for one cycle. A parallel `always_comb` block slices the buffer into named struct fields and drives the `decoded` output port continuously.

The `decoded` output is of type `itch_decoded_t` (defined in `itch_pkg`):

```systemverilog
typedef struct packed {
    logic [7:0]  msg_type;
    logic [63:0] order_ref;
    logic [63:0] stock_symbol;
    logic [31:0] price;
    logic [31:0] shares;
    logic        side;           // 1 = Buy, 0 = Sell
    logic [15:0] stock_locate;
    logic [31:0] cancelled_shares;
    logic [63:0] match_number;
} itch_decoded_t;
```

Fields not applicable to a message type are driven to zero.

---

### Testbench (UVM)

The testbench follows the standard UVM layered architecture:

```
┌─────────────────────────────────────────────────────┐
│  Test (itch_base_test / itch_rand_test)              │
│  ┌───────────────────────────────────────────────┐  │
│  │  Environment (itch_env)                        │  │
│  │  ┌─────────────────────┐  ┌────────────────┐  │  │
│  │  │  Agent (itch_agent) │  │  Scoreboard    │  │  │
│  │  │  ┌─────────────┐    │  │                │  │  │
│  │  │  │  Sequencer  │    │  │  exp_q[ ]      │  │  │
│  │  │  └──────┬──────┘    │  │     ▲          │  │  │
│  │  │         │ seq_item  │  │     │ write()  │  │  │
│  │  │  ┌──────▼──────┐    │  └─────┼──────────┘  │  │
│  │  │  │   Driver    │    │        │              │  │
│  │  │  └──────┬──────┘    │  ┌─────┴──────┐      │  │
│  │  │         │ vif       │  │  Monitor   │      │  │
│  │  │         │           │  └─────┬──────┘      │  │
│  │  └─────────┼───────────┘        │ vif         │  │
│  └────────────┼────────────────────┼─────────────┘  │
└───────────────┼────────────────────┼────────────────┘
                │                    │
         ┌──────▼────────────────────▼──────┐
         │    DUT: itch_parser_top           │
         └───────────────────────────────────┘
```

**Stimulus flow:**
1. A **Sequence** creates `itch_seq_item` objects, sets both `raw_bytes[]` (what to send) and the expected field values, pushes the item to the **scoreboard's expected queue**, then sends it to the **Sequencer**.
2. The **Driver** pulls items from the Sequencer and drives `byte_in` + `in_valid` one byte per clock through the interface.
3. The **Monitor** watches `out_valid`. When it pulses, it captures the `decoded` struct and broadcasts it.
4. The **Scoreboard** receives the broadcast, pops the front of its expected queue, and compares every relevant field. Passes and failures are counted and reported at the end.

---

### ModelSim ASE — Compilation Note

ModelSim ASE creates a separate `$unit` compilation scope per file, even within a single `vlog` command. This means a class defined in one `.sv` file is not visible to another `.sv` file compiled in the same invocation.

The solution used here is `tb/itch_tb_pkg.sv`: a single named SystemVerilog package that uses `` `include `` to pull all testbench class files into one shared scope. All classes then see each other, and `tb_top.sv` imports the package to register everything with the UVM factory before `run_test()` is called.

---

## Tests

| Test name | How it works | Messages |
|-----------|-------------|----------|
| `itch_base_test` (default) | Sends 4 hand-crafted messages with known hex values; every byte is explicitly set | 4 |
| `itch_rand_test` | Sends 4 corner-case messages (all-ones, all-zeros, etc.) then 46 random messages | 50 |

---

## License

MIT
