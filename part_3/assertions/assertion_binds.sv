`timescale 1ns/1ps

//////////////////////////////////////////////////////////////////////////
// Assertion reuse at the top level (Part 3).
// The DUT RTL is not edited. bind inserts the checkers into the design:
//   - one copy of matmul_top_assertions inside the top-level DUT
//   - one copy of pe_assertions inside every processing_element.
//     The 4x4 array has 16 PEs (g_row[0..3].g_col[0..3].pe), so this one
//     line creates 16 instances, each connected to its own PE's ports.
//////////////////////////////////////////////////////////////////////////

// TOP-LEVEL ASSERTIONS

bind matrix_multiplication_4x4_apb_no_ram matmul_top_assertions u_top_assertions (.*);

// PE-LEVEL ASSERTIONS, REUSED IN ALL 16 PEs

bind processing_element pe_assertions u_pe_assertions (.*);
