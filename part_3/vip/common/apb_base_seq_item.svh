/*--------------------------------------------------------------
 *  File Name 	: apb_base_seq_item.svh
 *  Title 		: This file contains basic transaciton for APB transfer.
 *  Author		: sefaveske@gmail.com	
 *  Date		: 08/20/2018
 *
 *               ##     ####   #    #
 *              #  #   #       #    #
 *             #    #   ####   #    #
 *             ######       #  #    #
 *             #    #  #    #   #  #
 *             #    #   ####     ##
 * ------------------------------------------------------------*/


`ifndef _APB_BASE_SEQ_ITEM_
`define _APB_BASE_SEQ_ITEM_

class apb_base_seq_item extends uvm_sequence_item;

    typedef enum {READ, WRITE} apb_transfer_direction_t;

    rand bit [`ADDR_WIDTH-1:0] addr;
    rand logic [`DATA_WIDTH-1:0] data;
    rand int delay;
    rand apb_transfer_direction_t apb_tr;

    `uvm_object_utils_begin(apb_base_seq_item)
        `uvm_field_int(addr, UVM_ALL_ON)
        `uvm_field_int(data, UVM_ALL_ON)
        `uvm_field_int(delay, UVM_ALL_ON)
        `uvm_field_enum(apb_transfer_direction_t, apb_tr, UVM_ALL_ON)
    `uvm_object_utils_end

    constraint c_addr {
        addr inside {[1:9]};
    }

    constraint c_delay {
        delay inside {[1:2]};
    }

    function new(string name = "apb_base_seq_item");
        super.new(name);
    endfunction

endclass

`endif
