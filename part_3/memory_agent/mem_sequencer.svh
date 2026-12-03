`ifndef MEM_SEQUENCER_SVH

`define MEM_SEQUENCER_SVH



class mem_sequencer extends uvm_sequencer #(mem_seq_item);



    `uvm_component_utils(mem_sequencer)





    // Constructor



    function new(

        string name = "mem_sequencer",

        uvm_component parent = null

    );



        super.new(name, parent);



    endfunction



endclass



`endif
