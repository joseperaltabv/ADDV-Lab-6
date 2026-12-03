`ifndef MATMUL_TB_PKG_SV

`define MATMUL_TB_PKG_SV



package matmul_tb_pkg;



    import uvm_pkg::*;



    import apb_common_pkg::*;



    import apb_master_pkg::*;



    import mem_pkg::*;



    `include "uvm_macros.svh"





    // Original APB sequence



    `include "matmul_apb_sequence.svh"





    // Split APB sequences



    `include "matmul_apb_split_sequences.svh"





    // Four-agent environment



    `include "matmul_env.svh"





    // Randomized self-checking test



    `include "matmul_test.svh"





endpackage



`endif
