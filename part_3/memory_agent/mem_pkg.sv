`ifndef MEM_PKG_SV
`define MEM_PKG_SV

`include "mem_defines.svh"

package mem_pkg;

    import uvm_pkg::*;

    `include "uvm_macros.svh"


    // Memory agent operating modes

    typedef enum {
        MEM_READ,
        MEM_WRITE
    } mem_mode_e;


    // Memory transaction

    `include "mem_seq_item.svh"


    // Memory sequencer

    `include "mem_sequencer.svh"


    // Infinite memory slsve sequence

    `include "mem_sequence.svh"


    // Memory driver

    `include "mem_driver.svh"


    // Memory agent

    `include "mem_agent.svh"


endpackage

`endif