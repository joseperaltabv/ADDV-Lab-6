`timescale 1ns/1ps

module matrix_multiplication_4x4_apb_no_ram
    import matmul_pkg::*;
(
    // APB interface

    input  logic        PCLK,
    input  logic        PRESETn,
    input  logic [9:0]  PADDR,
    input  logic        PWRITE,
    input  logic        PSEL,
    input  logic        PENABLE,
    input  logic [15:0] PWDATA,

    output logic [15:0] PRDATA,
    output logic        PREADY,


    // Matrix A memory

    output logic [AWIDTH-1:0] a_addr,
    input  vec_t a_data,
    output logic a_mem_access,


    // Matrix B memory

    output logic [AWIDTH-1:0] b_addr,
    input  vec_t b_data,
    output logic b_mem_access,


    // Matrix C memory

    output logic [AWIDTH-1:0] c_addr,
    output vec_t c_data_out,
    output logic c_data_available
);


    // CLOCK AND RESET

    logic clk;
    logic reset;
    logic pe_reset;

    assign clk      = PCLK;
    assign reset    = ~PRESETn;
    assign pe_reset = reset;


    // INTERNAL CONTROL SIGNALS

    logic start_mat_mul;
    logic done_mat_mul;

    logic [4:0] exception_flags;


    // MATRIX BASE ADDRESSES

    logic [AWIDTH-1:0] address_mat_a;
    logic [AWIDTH-1:0] address_mat_b;
    logic [AWIDTH-1:0] address_mat_c;


    // MATRIX ADDRESS STRIDES

    logic [ADDR_STRIDE_WIDTH-1:0] address_stride_a;
    logic [ADDR_STRIDE_WIDTH-1:0] address_stride_b;
    logic [ADDR_STRIDE_WIDTH-1:0] address_stride_c;


    // APB SLAVE

    apb_slave u_apb (

        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PADDR(PADDR),
        .PWRITE(PWRITE),
        .PSEL(PSEL),
        .PENABLE(PENABLE),
        .PWDATA(PWDATA),
        .PRDATA(PRDATA),
        .PREADY(PREADY),

        .start(start_mat_mul),
        .done(done_mat_mul),
        .flags(exception_flags),

        .address_mat_a(address_mat_a),
        .address_mat_b(address_mat_b),
        .address_mat_c(address_mat_c),

        .address_stride_a(address_stride_a),
        .address_stride_b(address_stride_b),
        .address_stride_c(address_stride_c)

    );


    // 4x4 INTEGER SYSTOLIC MATMUL

    matmul_4x4_systolic u_matmul_4x4 (

        .clk(clk),
        .reset(reset),
        .pe_reset(pe_reset),

        .start_mat_mul(start_mat_mul),
        .done_mat_mul(done_mat_mul),
        .exception_flags(exception_flags),

        .address_mat_a(address_mat_a),
        .address_mat_b(address_mat_b),
        .address_mat_c(address_mat_c),

        .address_stride_a(address_stride_a),
        .address_stride_b(address_stride_b),
        .address_stride_c(address_stride_c),

        .a_data(a_data),
        .b_data(b_data),

        .a_data_in('0),
        .b_data_in('0),
        .c_data_in('0),

        .a_data_out(),
        .b_data_out(),
        .c_data_out(c_data_out),

        .a_addr(a_addr),
        .b_addr(b_addr),
        .c_addr(c_addr),

        .a_mem_access(a_mem_access),
        .b_mem_access(b_mem_access),

        .c_data_available(c_data_available),

        .validity_mask_a_rows('1),
        .validity_mask_a_cols_b_rows('1),
        .validity_mask_b_cols('1),

        .final_mat_mul_size(8'd4),

        .a_loc(8'd0),
        .b_loc(8'd0)

    );

endmodule