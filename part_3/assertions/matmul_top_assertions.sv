`timescale 1ns/1ps

//////////////////////////////////////////////////////////////////////////
// Top-level assertions for the RAM-free matmul DUT (Part 3).
// Bound to matrix_multiplication_4x4_apb_no_ram in assertion_binds.sv,
// so every port below connects by name to a signal inside the DUT.
// The latencies come from the RTL in matmul.sv (4x4, final_mat_mul_size = 4):
//   clk_cnt counts up from 0 while start_mat_mul is high.
//   A and B are read while clk_cnt is 0..3          -> mem_access high 1..4 cycles after start
//   row_latch_en fires at clk_cnt = 4*4 - 4 - 1 + 3 = 14 -> c_data_available rises 15 cycles after start
//   done_mat_mul <= (clk_cnt == 17)                 -> done pulses 18 cycles after start
//////////////////////////////////////////////////////////////////////////

module matmul_top_assertions
    import matmul_pkg::*;
#(
    parameter int C_LATENCY    = 15,   // start_mat_mul rise -> c_data_available rise
    parameter int DONE_LATENCY = 18    // start_mat_mul rise -> done_mat_mul pulse
)
(
    input logic                         clk,
    input logic                         reset,
    input logic                         start_mat_mul,
    input logic                         done_mat_mul,
    input logic                         a_mem_access,
    input logic                         b_mem_access,
    input logic                         c_data_available,
    input logic [AWIDTH-1:0]            c_addr,
    input logic [AWIDTH-1:0]            address_mat_c,
    input logic [ADDR_STRIDE_WIDTH-1:0] address_stride_c
);

    // TOP 1: C OUTPUT STARTS A FIXED NUMBER OF CYCLES AFTER START

    property p_start_to_c_available;
        @(posedge clk) disable iff (reset)
        $rose(start_mat_mul) |-> ##C_LATENCY $rose(c_data_available);
    endproperty

    a_start_to_c_available: assert property (p_start_to_c_available)
        else $error("[TOP_ASSERT] c_data_available did not rise %0d cycles after start_mat_mul", C_LATENCY);

    // TOP 2: DONE IS A ONE-CYCLE PULSE THAT ENDS THE OPERATION

    property p_start_to_done;
        @(posedge clk) disable iff (reset)
        $rose(start_mat_mul) |-> ##DONE_LATENCY done_mat_mul ##1 (!done_mat_mul && !start_mat_mul);
    endproperty

    a_start_to_done: assert property (p_start_to_done)
        else $error("[TOP_ASSERT] done_mat_mul was not a single pulse %0d cycles after start_mat_mul", DONE_LATENCY);

    // TOP 3: A AND B ARE READ TOGETHER FOR EXACTLY 4 CYCLES

    property p_ab_read_burst;
        @(posedge clk) disable iff (reset)
        $rose(a_mem_access) |-> b_mem_access ##0
            (a_mem_access && b_mem_access)[*MAT_MUL_SIZE] ##1 (!a_mem_access && !b_mem_access);
    endproperty

    a_ab_read_burst: assert property (p_ab_read_burst)
        else $error("[TOP_ASSERT] a_mem_access/b_mem_access were not a %0d-cycle burst in lockstep", MAT_MUL_SIZE);

    // TOP 4: C IS WRITTEN TO 4 CONSECUTIVE STRIDED ADDRESSES

    property p_c_write_addresses;
        @(posedge clk) disable iff (reset)
        $rose(c_data_available) |-> (c_addr == address_mat_c) ##1
            (c_data_available && c_addr == $past(c_addr) + address_stride_c)[*MAT_MUL_SIZE-1] ##1
            !c_data_available;
    endproperty

    a_c_write_addresses: assert property (p_c_write_addresses)
        else $error("[TOP_ASSERT] C writes did not go to %0d addresses starting at address_mat_c with stride address_stride_c", MAT_MUL_SIZE);

endmodule
