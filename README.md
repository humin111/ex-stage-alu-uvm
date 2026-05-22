# EX-Stage ALU Functional Verification (UVM)

Complete UVM testbench for a 32-bit EX-Stage ALU covering arithmetic, logical, shift, and comparison operations.

## Project Structure

```
ex_stage_alu_uvm/
├── design/
│   └── alu.sv               # 32-bit ALU DUT (ADD/SUB/MUL/AND/OR/XOR/SLL/SRL/SRA/SLT)
├── tb/
│   ├── alu_pkg.sv           # Package: imports and op enum
│   ├── alu_if.sv            # Interface + clocking blocks
│   ├── alu_transaction.sv   # Sequence item with corner-case constraints
│   ├── alu_driver.sv        # Drives op/a/b to DUT
│   ├── alu_monitor.sv       # Captures all DUT outputs
│   ├── alu_scoreboard.sv    # Golden reference model — checks result + all flags
│   ├── alu_assertions.sv    # SVA: zero/negative flag consistency
│   ├── alu_sequences.sv     # Sequencer + 3 sequences
│   ├── alu_agent.sv         # Bundles Driver + Sequencer + Monitor
│   ├── alu_env.sv           # Connects Agent → Scoreboard
│   ├── alu_tests.sv         # 3 test classes
│   └── top_tb.sv            # Top-level entry point
└── scripts/
    └── run_regression.py    # Python regression runner
```

## What is Verified

| Check | Description |
|---|---|
| Result correctness | Golden model checks all 10 opcodes every transaction |
| Zero flag | SVA: set iff result == 0 |
| Negative flag | SVA: matches result[31] |
| Carry flag | Checked for ADD/SUB |
| Overflow flag | Signed overflow detection for ADD/SUB |

## Tests

| Test | Purpose |
|---|---|
| `alu_base_test` | 200 random transactions across all opcodes |
| `alu_overflow_test` | Targets MAX_INT+1, MIN_INT-1, zero-result corner cases |
| `alu_opcode_test` | 20 random transactions per opcode — full sweep |

## Running

```bash
# VCS compile
vcs -sverilog -ntb_opts uvm tb/top_tb.sv design/alu.sv

# Single test
./simv +UVM_TESTNAME=alu_base_test +ntb_random_seed=42

# Full regression
python3 scripts/run_regression.py
```
