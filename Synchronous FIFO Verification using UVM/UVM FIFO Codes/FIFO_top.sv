import test::*;
import uvm_pkg::*;
`include "uvm_macros.svh"

module FIFO_top ();

bit clk;
initial begin
	clk=0;
forever 
#100 clk = ~clk;
end

FIFO_interface fifo (clk);
FIFO DUT (fifo);
bind FIFO fifo_sva sVa (fifo);

initial begin
	uvm_config_db #(virtual FIFO_interface )::set( null , "*", "fifo"  , fifo );
	run_test ("fifo_test");
end

endmodule