`timescale 1ns/1ps



module testbench;



    import uvm_pkg::*;

    import matmul_tb_pkg::*;

    import mem_pkg::*;



    `include "uvm_macros.svh"





    // CLOCK AND RESET



    bit clk = 0;



    bit reset_n = 0;



    wire reset;



    assign reset = ~reset_n;



    always #10 clk = ~clk;





    // APB INTERFACE



    apb_if apb_vif(clk, reset_n);





    // MEMORY INTERFACES



    mem_if mem_a_vif(clk, reset);



    mem_if mem_b_vif(clk, reset);



    mem_if mem_c_vif(clk, reset);





    // RAM-FREE DUT



    matrix_multiplication_4x4_apb_no_ram dut (



        // APB interface



        .PCLK(clk),

        .PRESETn(reset_n),



        .PADDR(apb_vif.PADDR),

        .PWRITE(apb_vif.PWRITE),

        .PSEL(apb_vif.PSEL),

        .PENABLE(apb_vif.PENABLE),



        .PWDATA(apb_vif.PWDATA),

        .PRDATA(apb_vif.PRDATA),

        .PREADY(apb_vif.PREADY),





        // Matrix A memif



        .a_addr(mem_a_vif.addr),

        .a_data(mem_a_vif.data),

        .a_mem_access(mem_a_vif.enable),





        // Matrix B memif



        .b_addr(mem_b_vif.addr),

        .b_data(mem_b_vif.data),

        .b_mem_access(mem_b_vif.enable),





        // Matrix C memif



        .c_addr(mem_c_vif.addr),

        .c_data_out(mem_c_vif.data),

        .c_data_available(mem_c_vif.enable)



    );





    // RESET



    initial begin



        reset_n = 0;



        repeat (3) @(negedge clk);



        reset_n = 1;



        $display("[TB] Reset released");



    end





    // CONFIGURE VIRTUAL INTERFACES

    // AND START UVM



    initial begin



        // APB vif



        uvm_config_db #(virtual apb_if)::set(

            null,

            "*",

            "apb_vif",

            apb_vif

        );





        // Matrix A vif



        uvm_config_db #(virtual mem_if)::set(

            null,

            "uvm_test_top.env.agent_a.driver",

            "mem_vif",

            mem_a_vif

        );





        // Matrix B vif



        uvm_config_db #(virtual mem_if)::set(

            null,

            "uvm_test_top.env.agent_b.driver",

            "mem_vif",

            mem_b_vif

        );





        // Matrix C virtual interface



        uvm_config_db #(virtual mem_if)::set(

            null,

            "uvm_test_top.env.agent_c.driver",

            "mem_vif",

            mem_c_vif

        );





        // Start the UVM test



        run_test("matmul_test");



    end





    // SIMULATION TIMEOUT



    initial begin



        #20000;



        `uvm_fatal(

            "TIMEOUT",

            "Part 3 simulation did not complete"

        )



    end





    // ERROR INJECTION (PART 3)
    // +INJECT=PE  : force out_a of PE(1,2) to a wrong value for 2 cycles.
    //               pe_assertions a_pass_a fails in that PE only, and the
    //               wrong A value reaches PE(1,3), so matrix C is also wrong.
    // +INJECT=TOP : hold c_data_available low for the first C write cycle
    //               (3 negedges, so the low value is sampled at that edge).
    //               matmul_top_assertions a_start_to_c_available and
    //               a_c_write_addresses fail.

    string inject;

    initial begin

        if ($value$plusargs("INJECT=%s", inject)) begin

            // Wait for the matmul to start
            @(posedge dut.start_mat_mul);

            if (inject == "PE") begin

                repeat (6) @(negedge clk);
                $display("[TB] %0t: force dut.u_matmul_4x4.u_systolic_pe_matrix.g_row[1].g_col[2].pe.out_a = 8'hFF", $time);
                force dut.u_matmul_4x4.u_systolic_pe_matrix.g_row[1].g_col[2].pe.out_a = 8'hFF;
                repeat (2) @(negedge clk);
                release dut.u_matmul_4x4.u_systolic_pe_matrix.g_row[1].g_col[2].pe.out_a;
                $display("[TB] %0t: release PE(1,2) out_a", $time);

            end
            else if (inject == "TOP") begin

                repeat (14) @(negedge clk);
                $display("[TB] %0t: force dut.u_matmul_4x4.c_data_available = 0", $time);
                force dut.u_matmul_4x4.c_data_available = 1'b0;
                repeat (3) @(negedge clk);
                release dut.u_matmul_4x4.c_data_available;
                $display("[TB] %0t: release c_data_available", $time);

            end

        end

    end





    // WAVEFORM



    initial begin



`ifdef VERILATOR



        // VCD for Surfer



        $dumpfile("waves.vcd");



        $dumpvars(0, testbench);



`else



        $fsdbDumpfile("lab6_part3.fsdb");



        $fsdbDumpvars(0, testbench, "+all");



        $fsdbDumpMDA();



`endif



    end



endmodule
