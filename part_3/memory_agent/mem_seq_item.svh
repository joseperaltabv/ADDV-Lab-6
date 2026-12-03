`ifndef MEM_SEQ_ITEM_SVH

`define MEM_SEQ_ITEM_SVH



class mem_seq_item extends uvm_sequence_item;



    // Transaction



    logic [`MEM_ADDR_WIDTH-1:0] addr;



    logic [`MEM_DATA_WIDTH-1:0] data;



    mem_mode_e dir;





    // Factory registration and field printing



    `uvm_object_utils_begin(mem_seq_item)



        `uvm_field_int(addr, UVM_ALL_ON)



        `uvm_field_int(data, UVM_ALL_ON)



        `uvm_field_enum(mem_mode_e, dir, UVM_ALL_ON)



    `uvm_object_utils_end





    // Constructor



    function new(string name = "mem_seq_item");



        super.new(name);



    endfunction



endclass



`endif
