package cvg_pck ;
			import sequence_item::*;
			import shared_pck::*;
			
		import uvm_pkg::*;
		
`include "uvm_macros.svh"

class fifo_coverage extends uvm_component  ;
`uvm_component_utils(fifo_coverage)	

uvm_analysis_export #(fifo_seq_item) cov_export ;
uvm_tlm_analysis_fifo #(fifo_seq_item) cov_fifo ;
fifo_seq_item seq_item_cov ;

   covergroup fifo_cvg ;
       
        wr_cp : coverpoint seq_item_cov.wr_en {
            bins low_wr_en =  {0};
            bins high_wr_en = {1};
        }
        
        rd_cp : coverpoint seq_item_cov.rd_en {
            bins low_rd_en =  {0};
            bins high_rd_en = {1};
        }

        wr_ack_cp : coverpoint seq_item_cov.wr_ack {
            bins low_wr_ack =  {0};
            bins high_wr_ack = {1};
        }
        
        overflow_cp : coverpoint seq_item_cov.overflow{
            bins low_overflow =  {0};
            bins high_overflow= {1};
        }

        empty_cp : coverpoint seq_item_cov.empty {
            bins low_empty =  {0};
            bins high_empty = {1};
        }
        
        full_cp : coverpoint seq_item_cov.full{
            bins low_full =  {0};
            bins high_full = {1};
        }

        underflow_cp : coverpoint seq_item_cov.underflow {
            bins low_underflow =  {0};
            bins high_underflow = {1};
        }
        
        almost_empty_cp : coverpoint seq_item_cov.almostempty{
            bins low_almostempty =  {0};
            bins high_almostempty = {1};
        }

           almost_full_cp : coverpoint seq_item_cov.almostfull{
             bins low_almostfull =  {0};
            bins high_almostfull = {1};
        }


       wr_ack_cross: cross wr_cp, rd_cp, wr_ack_cp {
           bins bin1 = binsof(wr_cp) && binsof (rd_cp) && binsof(wr_ack_cp);
        }

        overflow_cross : cross wr_cp, rd_cp, overflow_cp {
           bins bin2 = binsof(wr_cp) && binsof (rd_cp) && binsof(overflow_cp);
        }

        empty_cross : cross wr_cp, rd_cp, empty_cp {
           bins bin3 = binsof(wr_cp) && binsof (rd_cp) && binsof(empty_cp);
        }

        full_cross : cross wr_cp, rd_cp, full_cp {
           bins bin4 = binsof(wr_cp) && binsof (rd_cp) && binsof(full_cp);
        }

        underflow_cross : cross wr_cp, rd_cp, underflow_cp {
            bins bin5 =binsof(wr_cp) && binsof (rd_cp) && binsof(underflow_cp);
        }

        almostempty_cross : cross wr_cp, rd_cp, almost_empty_cp {
           bins bin6 = binsof(wr_cp) && binsof (rd_cp) && binsof(almost_empty_cp);
        }

        almostfull_cross : cross wr_cp, rd_cp, almost_full_cp {
           bins bin7 = binsof(wr_cp) && binsof (rd_cp) && binsof(almost_full_cp);
        }

    endgroup

function new ( string name = "fifo_coverage" , uvm_component parent = null );
	super.new(name, parent );
	fifo_cvg = new();
endfunction

function void build_phase( uvm_phase phase );
super.build_phase (phase);
cov_export = new ("cov_export" , this);
cov_fifo = new ("cov_fifo" , this);
endfunction

function void connect_phase( uvm_phase phase );
super.connect_phase (phase);
cov_export.connect(cov_fifo.analysis_export);
endfunction

task run_phase (uvm_phase phase);
super.run_phase (phase);
forever begin
cov_fifo.get(seq_item_cov);
fifo_cvg.sample();	
end
endtask

endclass
endpackage