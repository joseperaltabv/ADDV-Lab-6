`ifndef MEM_IF_SV
`define MEM_IF_SV

`include "mem_defines.svh"

interface mem_if (
    input logic clk,
    input logic reset
);

    logic [`MEM_ADDR_WIDTH-1:0] addr;

    logic [`MEM_DATA_WIDTH-1:0] data;

    logic enable;

endinterface

`endif