package sequencer;
	import sequence_item::*;
	import uvm_pkg::*;
`include "uvm_macros.svh"
class my_sequencer extends uvm_sequencer #(fifo_seq_item) ;
	 `uvm_component_utils(my_sequencer)
	 
 function new(string name="my_sequencer",uvm_component parent=null);
    super.new(name,parent);
 endfunction


endclass
endpackage