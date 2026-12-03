`timescale 1ns/1ps

//////////////////////////////////////////////////////////////////////////
// Unit-level assertions for one processing_element (Part 3).
// Written against the processing_element ports only, so the same module
// can check a PE on its own (unit level) or every PE inside the matmul.
// assertion_binds.sv binds it to the processing_element module, which
// gives 16 instances in the 4x4 systolic array.
//
// PE timing (matmul.sv):
//   out_a, out_b : one flop  -> input value appears 1 cycle later
//   out_c        : seq_mac is a_flop/b_flop -> mult -> out, so the product
//                  of in_a and in_b is added to out_c 3 cycles after it enters
//////////////////////////////////////////////////////////////////////////

module pe_assertions
    import matmul_pkg::*;
(
    input logic  clk,
    input logic  reset,
    input data_t in_a,
    input data_t in_b,
    input data_t out_a,
    input data_t out_b,
    input data_t out_c
);

    // Show where each bound copy lives (16 lines at the top level)

    initial $display("[PE_ASSERT] pe_assertions bound at %m");

    // PE 1: A IS PASSED TO THE RIGHT NEIGHBOR AFTER 1 CYCLE

    property p_pass_a;
        @(posedge clk) disable iff (reset)
        !$past(reset) |-> (out_a == $past(in_a));
    endproperty

    a_pass_a: assert property (p_pass_a)
        else $error("[PE_ASSERT] %m: out_a=%0d but in_a one cycle earlier was %0d", $sampled(out_a), $past(in_a));

    // PE 2: B IS PASSED TO THE NEIGHBOR BELOW AFTER 1 CYCLE

    property p_pass_b;
        @(posedge clk) disable iff (reset)
        !$past(reset) |-> (out_b == $past(in_b));
    endproperty

    a_pass_b: assert property (p_pass_b)
        else $error("[PE_ASSERT] %m: out_b=%0d but in_b one cycle earlier was %0d", $sampled(out_b), $past(in_b));

    // PE 3: OUT_C ACCUMULATES IN_A * IN_B (3-CYCLE MAC PIPELINE, 8-BIT WRAP)

    property p_mac;
        @(posedge clk) disable iff (reset)
        (!$past(reset, 1) && !$past(reset, 2) && !$past(reset, 3)) |->
            (out_c == data_t'($past(out_c) + $past(in_a, 3) * $past(in_b, 3)));
    endproperty

    a_mac: assert property (p_mac)
        else $error("[PE_ASSERT] %m: out_c=%0d is not old out_c + in_a*in_b from 3 cycles earlier", $sampled(out_c));

    // PE 4: RESET CLEARS ALL OUTPUTS

    property p_reset_clears;
        @(posedge clk)
        reset |=> (out_a == '0 && out_b == '0 && out_c == '0);
    endproperty

    a_reset_clears: assert property (p_reset_clears)
        else $error("[PE_ASSERT] %m: outputs not cleared one cycle after reset");

endmodule
