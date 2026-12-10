module FIFO_top ();
	import f1::*;
import f2::*;
import f3::*;
import shared_pck::*;
bit clk;
FIFO_transaction f = new ;

initial begin
	clk=0;
forever 
#100 clk = ~clk;

end

FIFO_interface fifo (clk);
FIFO DUT (fifo);
FIFO_tb tb (fifo);
FIFO_monitor monitor (fifo);


endmodule