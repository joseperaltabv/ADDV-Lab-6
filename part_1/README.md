
# Lab 6 - Part 1

## Overview

This part implements a UVM verification environment for a 4x4 integer systolic matrix multiplier originally developed in Lab 3.

The original SystemVerilog APB read and write tasks are replaced with a UVM APB master agent. The internal RAM modules for matrices A, B, and C remain inside the DUT.

## Implementation

- Integration of an APB master UVM agent.
- Modification of the APB VIP to support a 10-bit address bus and a 16-bit data bus.
- Implementation of a custom APB sequence to configure matrix base addresses and strides.
- APB START register configuration and DONE register polling.
- Automatic comparison of the calculated matrix C against the expected result.
- Implementation of seven UVM debugging features.

## Verification Environment

The UVM environment contains an APB master agent consisting of a driver, monitor, and sequencer.

The UVM test starts the APB sequence, which performs the following operations:

1. Configure the base addresses of matrices A, B, and C.
2. Configure the address strides.
3. Write to the START register.
4. Poll the DONE register until multiplication is completed.
5. Request the automatic comparison of matrix C.

The original hierarchical RAM initialization and result-checking mechanisms are preserved.

## Compilation and Simulation

The implementation was compiled and tested using Synopsys VCS with UVM support.

### Compile

make comp

### Run Simulation

make run SEED=244

### Compile and Run

make

### Open Verdi Waveforms

make waves

### Clean Generated Files

make clean

## UVM Debugging Features

### 1. Print UVM Topology

make run EXTRA_ARGS=+PRINT_TOPOLOGY

### 2. Configuration Database Trace

make run EXTRA_ARGS=+UVM_CONFIG_DB_TRACE

### 3. Component Printing

make run EXTRA_ARGS=+PRINT_ENV

### 4. Transaction Object Printing

make run EXTRA_ARGS=+PRINT_APB_OBJECT

### 5. Objection Trace

make run EXTRA_ARGS=+UVM_OBJECTION_TRACE

### 6. Phase Trace

make run EXTRA_ARGS=+UVM_PHASE_TRACE

### 7. UVM_HIGH Verbosity

make run VERBOSITY=UVM_HIGH

## Simulation Results

- Matrix elements checked: 16
- Mismatched memory words: 0
- UVM warnings: 0
- UVM errors: 0
- UVM fatal errors: 0
- Simulation completion time: 940 ns
- Final result: PASSED

## Conclusion

The APB master agent was successfully integrated into the matrix multiplier verification environment. All 16 matrix elements were verified correctly, and all seven required UVM debugging features were successfully demonstrated.
