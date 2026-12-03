
# Lab 6 - Part 3

## Overview

This part adds assertions to the Part 2 UVM environment and shows checker reuse from the unit level (processing_element) to the top level (the RAM-free matrix multiplier).

The DUT, the memory agents, the APB agent and the randomized self-checking test are the same as in Part 2. The DUT RTL is not edited: all assertions are attached with bind.

## Implementation

- Four top-level assertions on the RAM-free DUT (assertions/matmul_top_assertions.sv).
- Four PE-level assertions written against the processing_element ports (assertions/pe_assertions.sv).
- Reuse at the top level with bind (assertions/assertion_binds.sv). One bind line creates 16 copies, one inside each PE of the 4x4 array.
- Error injection with force and release from the testbench, selected with +INJECT=PE or +INJECT=TOP.
- Verilator and Surfer targets in the Makefile, modeled on serialalu_uvm/Makefile from the course ADDV-labs repository.

## Files

| File | Description |
|---|---|
| assertions/matmul_top_assertions.sv | Top-level assertions: start to c_data_available latency, done pulse, A/B read burst, C write addresses |
| assertions/pe_assertions.sv | PE-level assertions: A pass-through, B pass-through, MAC accumulation, reset |
| assertions/assertion_binds.sv | bind statements that attach both checkers to the DUT |
| tb/testbench.sv | Part 2 testbench plus the force/release error injection and a VCD dump for Verilator |
| tb/matmul_test.svh | Part 2 test. Under Verilator the matrices are filled with $urandom_range (no SAT solver on Apporto) |
| surfer_signals.txt | Surfer command file that loads the signals of the +INJECT=PE run |
| design/, memory_agent/, vip/, tb/ (other files) | Unchanged from Part 2 |

## Top-Level Assertions

1. a_start_to_c_available: c_data_available rises 15 cycles after start_mat_mul rises.
2. a_start_to_done: done_mat_mul pulses for one cycle 18 cycles after start_mat_mul rises, and start_mat_mul is cleared after it.
3. a_ab_read_burst: a_mem_access and b_mem_access rise together and stay high for exactly 4 cycles.
4. a_c_write_addresses: matrix C is written to 4 consecutive addresses, starting at address_mat_c with step address_stride_c.

## PE-Level Assertions

1. a_pass_a: out_a equals in_a from one cycle earlier.
2. a_pass_b: out_b equals in_b from one cycle earlier.
3. a_mac: out_c equals the old out_c plus in_a * in_b from 3 cycles earlier (the MAC has a 3-stage pipeline, 8-bit wrap).
4. a_reset_clears: one cycle after reset, out_a, out_b and out_c are 0.

## Compilation and Simulation (VCS)

### Compile

make comp

### Run Simulation

make run SEED=244

### Inject an Error into PE(1,2)

make run EXTRA_ARGS=+INJECT=PE

### Inject an Error on c_data_available

make run EXTRA_ARGS=+INJECT=TOP

### Open Verdi Waveforms

make waves

## Verilator and Surfer

Clone https://github.com/advent-lab/ADDV-labs and source its setup script in a new terminal. The script puts GCC 14 first in PATH, which breaks VCS, so VCS and Verilator are run in separate terminals.

source ~/ADDV-labs/UVM/enable_surfer_verilator.sh

### Compile and Run with Verilator

make verilator UVM_HOME=~/ADDV-labs/UVM EXTRA_ARGS=+INJECT=PE

### Open the Waveform in Surfer

make surfer

### Clean Generated Files

make clean
