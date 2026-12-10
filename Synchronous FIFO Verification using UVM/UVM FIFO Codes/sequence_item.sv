package sequence_item;
	import shared_pck::*;
	
	import uvm_pkg::*;
`include "uvm_macros.svh"
	
class fifo_seq_item extends uvm_sequence_item;
	`uvm_object_utils(fifo_seq_item)

parameter FIFO_WIDTH = 16;
parameter FIFO_DEPTH = 8;

rand logic [FIFO_WIDTH-1:0] data_in;
rand logic rst_n ;
 rand logic wr_en ;
 rand logic rd_en;
 logic clk ;
logic [FIFO_WIDTH-1:0] data_out;
logic wr_ack, overflow  ;
logic underflow;
logic full, empty, almostfull, almostempty;



function new(string name="fifo_seq_item");
    super.new(name);
endfunction

    constraint x1 {
        rst_n dist { 0:/3 , 1:/97 };
        wr_en dist { 1:/70 , 0:/ 30 };
        rd_en dist { 1:/30 , 0:/ 70 };
    }

    constraint c1 {

  if (rst_n==0){
     wr_en==0 ;
     rd_en==0 ;
  }    
    }

function string convert2string();
return $sformatf("%s rst_n=0b%0b,wr_en=0b%0b, rd_en= 0b%0b, data_in=0b%0b, data_out=0b%0b, wr_ack=0b%0b, overflow=0b%0b, underflow=0b%0b, full=0b%0b, empty=0b%0b, almostfull=0d%0d , almostempty=0b%0b",
  super.convert2string(),rst_n,wr_en,rd_en,data_in,data_out, wr_ack, overflow ,underflow,full , empty, almostfull, almostempty);
endfunction

function string convert2string_stimulus();
return $sformatf("rst_n=0b%0b,wr_en=0b%0b, rd_en= 0b%0b, data_in=0b%0b, data_out=0b%0b, wr_ack=0b%0b, overflow=0b%0b, underflow=0b%0b, full=0b%0b, empty=0b%0b, almostfull=0d%0d , almostempty=0b%0b",
  rst_n,wr_en,rd_en,data_in,data_out, wr_ack, overflow ,underflow,full , empty, almostfull, almostempty);
endfunction

endclass
endpackage