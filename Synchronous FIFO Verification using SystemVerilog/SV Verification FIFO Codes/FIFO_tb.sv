import f1::*;
import f3::*;
import f2::*;

module FIFO_tb ( FIFO_interface.TEST fifo );

import shared_pck::*;

FIFO_transaction tr = new ;
FIFO_scoreboard score = new;

initial begin
fifo.rst_n=0 ;
@(negedge fifo.clk);
fifo.rst_n=1;
	
for (int i = 0; i < 1000; i++) begin
	assert(tr.randomize());
	fifo.data_in=tr.data_in;
	fifo.rst_n=tr.rst_n;
	fifo.wr_en=tr.wr_en;
	fifo.rd_en=tr.rd_en;
	@(negedge fifo.clk);
end
test_finished = 1 ;
end


endmodule