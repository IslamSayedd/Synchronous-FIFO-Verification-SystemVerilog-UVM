import f1::*;
import f2::*;
import f3::*;

module FIFO_monitor ( FIFO_interface.MONITOR fifo );

import shared_pck::*;

FIFO_transaction tr = new ;
FIFO_coverage cvg = new ;
FIFO_scoreboard score = new;

initial begin

	forever begin
@(negedge fifo.clk);

tr.data_in=fifo.data_in;
tr.rst_n=fifo.rst_n;
tr.wr_en=fifo.wr_en;
tr.rd_en=fifo.rd_en;
tr.data_out=fifo.data_out;
tr.wr_ack=fifo.wr_ack;
tr.overflow=fifo.overflow;
tr.full=fifo.full;
tr.empty=fifo.empty;
tr.almostfull=fifo.almostfull;
tr.almostempty=fifo.almostempty;
tr.underflow=fifo.underflow;
		
		fork
			begin
			cvg.sample_data(tr);
		end
		begin
			@(posedge fifo.clk);
			score.check_data(tr);
		end
		join

		if(test_finished) begin
			$display("simulation complete , error count = 0d%0d , correct count = 0d%0d " , error_count , correct_count);
			$stop;
		end
	end

end
endmodule