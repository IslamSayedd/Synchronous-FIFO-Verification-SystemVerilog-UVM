package sequence_pck ; 
    import shared_pck::*;
    import sequence_item::*;
	import uvm_pkg::*;
`include "uvm_macros.svh"

class fifo_reset_sequence extends uvm_sequence #( fifo_seq_item );
`uvm_object_utils(fifo_reset_sequence)

fifo_seq_item seq_item ;

function new(string name="fifo_reset_sequence");
    super.new(name);
endfunction

task body ;

seq_item = fifo_seq_item :: type_id :: create ("seq_item");
start_item (seq_item);
seq_item.rst_n = 0;
seq_item.wr_en = 0;
seq_item.rd_en = 0;
seq_item.data_in = 0;
finish_item (seq_item);
endtask
endclass

class fifo_main_write_only_sequence extends uvm_sequence #( fifo_seq_item );
`uvm_object_utils(fifo_main_write_only_sequence)
fifo_seq_item seq_item ;

function new(string name="fifo_main_write_only_sequence");
    super.new(name);
endfunction

task body ;
repeat (8) begin
seq_item = fifo_seq_item::type_id::create("seq_item");
start_item(seq_item);
assert (seq_item.randomize() with{ wr_en==1 ; rd_en==0 ; rst_n==1;} );	
finish_item(seq_item);
end

endtask
endclass


class fifo_main_read_only_sequence extends uvm_sequence #( fifo_seq_item );
`uvm_object_utils(fifo_main_read_only_sequence)
fifo_seq_item seq_item ;

function new(string name="fifo_main_read_only_sequence");
    super.new(name);
endfunction

task body ;
repeat (8) begin
seq_item = fifo_seq_item::type_id::create("seq_item");
start_item(seq_item);
assert (seq_item.randomize() with{ wr_en==0 ; rd_en==1 ; rst_n==1;} ); 
seq_item.rd_en = 1;
seq_item.wr_en = 0; 
finish_item(seq_item);
end

endtask
endclass


class fifo_main_read_write_sequence extends uvm_sequence #( fifo_seq_item );
`uvm_object_utils(fifo_main_read_write_sequence)
fifo_seq_item seq_item ;

function new(string name="fifo_main_read_write_sequence");
    super.new(name);
endfunction

task body ;
repeat (1000) begin
seq_item = fifo_seq_item::type_id::create("seq_item");
start_item(seq_item);
assert (seq_item.randomize());  
finish_item(seq_item);
end

endtask

endclass

endpackage
