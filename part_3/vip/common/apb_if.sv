/*--------------------------------------------------------------
 *  File Name 	: apb_if.sv
 *  Title 		: APB interface
 *  Author		: sefaveske@gmail.com	
 *  Date		: 08/19/2018
 *
 *               ##     ####   #    #
 *              #  #   #       #    #
 *             #    #   ####   #    #
 *             ######       #  #    #
 *             #    #  #    #   #  #
 *             #    #   ####     ##
 * ------------------------------------------------------------*/

`ifndef _APB_IF_
`define _APB_IF_

`include "apb_defines.svh"

interface apb_if(input bit PCLK, PRESET_N);

    // APB SIGNALS

    logic [`ADDR_WIDTH-1:0] PADDR;
    logic [`DATA_WIDTH-1:0] PWDATA;
    logic [`DATA_WIDTH-1:0] PRDATA;

    logic PSEL;
    logic PENABLE;
    logic PWRITE;
    logic PREADY;


    // MASTER - CLOCKING BLOCK

    clocking master_cb @(posedge PCLK);

        output PADDR;
        output PSEL;
        output PENABLE;
        output PWRITE;
        output PWDATA;

        input PRDATA;
        input PREADY;

    endclocking : master_cb


    // SLAVE - CLOCKING BLOCK

    clocking slave_cb @(posedge PCLK);

        input PADDR;
        input PSEL;
        input PENABLE;
        input PWRITE;
        input PWDATA;

        output PRDATA;
        output PREADY;

    endclocking : slave_cb


    // MASTER - MODPORT

    modport master (

        input PRDATA,
        input PREADY,
        input PRESET_N,

        output PADDR,
        output PSEL,
        output PENABLE,
        output PWRITE,
        output PWDATA

    );


    // SLAVE - MODPORT

    modport slave (

        input PADDR,
        input PSEL,
        input PENABLE,
        input PWRITE,
        input PWDATA,
        input PRESET_N,

        output PRDATA,
        output PREADY

    );


    // APB PHASE DEF

    `define IDLE   (!PSEL & !PENABLE)
    `define SETUP  ( PSEL & !PENABLE)
    `define ACCESS ( PSEL &  PENABLE)


    // APB PHASE SEQUENCES

    sequence idle_phase;

        !PSEL && !PENABLE;

    endsequence


    sequence setup_phase;

        PSEL && !PENABLE;

    endsequence


    sequence access_phase;

        PSEL && PENABLE;

    endsequence


    // ASSERTIONS

    property psel_valid;

        @(posedge PCLK)
        disable iff (!PRESET_N)

        !$isunknown(PSEL);

    endproperty

    assert property (psel_valid);

    cover property (psel_valid);


    // ADDRESS MUST REMAIN STABLE

    property setup_to_stable_1;

        @(posedge PCLK)
        disable iff (!PRESET_N)

        setup_phase |=> $stable(PADDR);

    endproperty

    assert property (setup_to_stable_1)
        else $error("APB address stability assertion failed");


    // WRITE DATA MUST REMAIN STABLE

    property setup_to_stable_2;

        @(posedge PCLK)
        disable iff (!PRESET_N)

        setup_phase |=> $stable(PWDATA);

    endproperty

    assert property (setup_to_stable_2)
        else $error("APB data stability assertion failed");


    // PSEL MUST REMAIN ASSERTED

    property setup_to_stable_3;

        @(posedge PCLK)
        disable iff (!PRESET_N)

        setup_phase |=> $stable(PSEL);

    endproperty

    assert property (setup_to_stable_3)
        else $error("APB PSEL stability assertion failed");


    // VALID WRITE TRANSFER

    property write_transfer;

        @(posedge PCLK)
        disable iff (!PRESET_N)

        (PSEL && PWRITE && PENABLE)
        |->
        ($stable(PWDATA) and ##[1:$] $fell(PENABLE));

    endproperty

    assert property (write_transfer)
        else $error("APB write transfer assertion failed");


    // VALID READ TRANSFER

    property read_transfer;

        @(posedge PCLK)
        disable iff (!PRESET_N)

        (PSEL && !PWRITE && PENABLE && PREADY)
        |-> !$isunknown(PRDATA);

    endproperty

    assert property (read_transfer)
        else $error("APB read transfer assertion failed");


endinterface

`endif