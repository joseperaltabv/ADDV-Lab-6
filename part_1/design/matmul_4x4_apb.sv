
`timescale 1ns/1ps

module matrix_multiplication_4x4_apb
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

    // RAM A interface
    input  logic [AWIDTH-1:0] bram_addr_a_ext,
    input  vec_t bram_wdata_a_ext,
    input  logic [MASK_WIDTH-1:0] bram_we_a_ext,
    output vec_t bram_rdata_a_ext,

    // RAM B interface
    input  logic [AWIDTH-1:0] bram_addr_b_ext,
    input  vec_t bram_wdata_b_ext,
    input  logic [MASK_WIDTH-1:0] bram_we_b_ext,
    output vec_t bram_rdata_b_ext,

    // RAM C interface
    input  logic [AWIDTH-1:0] bram_addr_c_ext,
    input  vec_t bram_wdata_c_ext,
    input  logic [MASK_WIDTH-1:0] bram_we_c_ext,
    output vec_t bram_rdata_c_ext
);

    // Clock and reset

    logic clk;
    logic reset;
    logic pe_reset;

    assign clk      = PCLK;
    assign reset    = ~PRESETn;
    assign pe_reset = reset;

    // Internal control signals

    logic start_mat_mul;
    logic done_mat_mul;

    logic [4:0] exception_flags;

    logic [AWIDTH-1:0] address_mat_a;
    logic [AWIDTH-1:0] address_mat_b;
    logic [AWIDTH-1:0] address_mat_c;

    logic [ADDR_STRIDE_WIDTH-1:0] address_stride_a;
    logic [ADDR_STRIDE_WIDTH-1:0] address_stride_b;
    logic [ADDR_STRIDE_WIDTH-1:0] address_stride_c;

    // Internal memory signals

    logic [AWIDTH-1:0] a_addr;
    logic [AWIDTH-1:0] b_addr;
    logic [AWIDTH-1:0] c_addr;

    vec_t a_data;
    vec_t b_data;
    vec_t c_data_out;

    logic c_data_available;
    logic [MASK_WIDTH-1:0] we_c;

    assign we_c = {MASK_WIDTH{c_data_available}};

    // -----------------------------------------
    // APB slave
    // -----------------------------------------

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

    // -----------------------------------------
    // Matrix A RAM
    // -----------------------------------------

    ram matrix_A (
        .clk(clk),

        .addr0(a_addr),
        .d0('0),
        .we0('0),
        .q0(a_data),

        .addr1(bram_addr_a_ext),
        .d1(bram_wdata_a_ext),
        .we1(bram_we_a_ext),
        .q1(bram_rdata_a_ext)
    );

    // -----------------------------------------
    // Matrix B RAM
    // -----------------------------------------

    ram matrix_B (
        .clk(clk),

        .addr0(b_addr),
        .d0('0),
        .we0('0),
        .q0(b_data),

        .addr1(bram_addr_b_ext),
        .d1(bram_wdata_b_ext),
        .we1(bram_we_b_ext),
        .q1(bram_rdata_b_ext)
    );

    // -----------------------------------------
    // Matrix C RAM
    // -----------------------------------------

    ram matrix_C (
        .clk(clk),

        .addr0(c_addr),
        .d0(c_data_out),
        .we0(we_c),
        .q0(),

        .addr1(bram_addr_c_ext),
        .d1(bram_wdata_c_ext),
        .we1(bram_we_c_ext),
        .q1(bram_rdata_c_ext)
    );

    // -----------------------------------------
    // Original 4x4 integer matrix multiplier
    // -----------------------------------------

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

        .c_data_available(c_data_available),

        .validity_mask_a_rows('1),
        .validity_mask_a_cols_b_rows('1),
        .validity_mask_b_cols('1),

        .final_mat_mul_size(8'd4),
        .a_loc(8'd0),
        .b_loc(8'd0)
    );

endmodule
