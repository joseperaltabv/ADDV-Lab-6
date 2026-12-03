`ifndef MEM_SEQUENCE_SVH

`define MEM_SEQUENCE_SVH



class mem_sequence extends uvm_sequence #(mem_seq_item);



    `uvm_object_utils(mem_sequence)





    // Constructor



    function new(string name = "mem_sequence");



        super.new(name);



    endfunction





    // Infinite slave sequence



    virtual task body();



        mem_seq_item tr;



        forever begin



            tr = mem_seq_item::type_id::create("tr");



            start_item(tr);



            finish_item(tr);



        end



    endtask



endclass



`endif
