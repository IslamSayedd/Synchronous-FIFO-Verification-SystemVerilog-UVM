package scoreboard_pck; 
import shared_pck::*;
import sequence_item::*;
import agent_pck::*;
import config_pck::*;
import uvm_pkg::*;

`include "uvm_macros.svh"

class fifo_scoreboard extends uvm_scoreboard;
	`uvm_component_utils(fifo_scoreboard)

uvm_analysis_export #(fifo_seq_item) sb_export ;
uvm_tlm_analysis_fifo #( fifo_seq_item ) sb_fifo;
fifo_seq_item seq_item_sb ;


function new(string name ="fifo_scoreboard",uvm_component parent=null);
	super.new(name,parent);
endfunction 


function void build_phase(uvm_phase phase);
super.build_phase(phase);
sb_export = new ("sb_export" , this);
sb_fifo = new ("sb_fifo" , this);

endfunction

function void connect_phase(uvm_phase phase);
	super.connect_phase(phase);
	sb_export.connect(sb_fifo.analysis_export);
endfunction

   task run_phase (uvm_phase phase);
        super.run_phase(phase);
        forever begin
        	sb_fifo.get(seq_item_sb);
        	reference_model (seq_item_sb);

        	if (seq_item_sb.data_out != data_out_ref) begin
        		
        		`uvm_error("run_phase", $sformatf("comparison failure: %s, the design out = %0d , expected: %0d", seq_item_sb.convert2string(), seq_item_sb.data_out ,data_out_ref));

        			error_count++ ;

        	end
        	else begin
        		`uvm_info("run_phase" , $sformatf("comparison success:%s", seq_item_sb.convert2string() ) , UVM_HIGH );
        		correct_count++;
        	end

        end

endtask

task reference_model( fifo_seq_item trans);

    if (!trans.rst_n) begin
        
        wr_ptr = 0;
        rd_ptr = 0;
        count = 0;
        overflow_ref = 0;
        underflow_ref=0;
        wr_ack_ref = 0;
        full_ref = 0;
        empty_ref = 1;
        almostfull_ref = 0;
        almostempty_ref = 0;
    end 
    else begin
       
        if (trans.wr_en && !full_ref) begin
            mem[wr_ptr] = trans.data_in;
            wr_ptr = (wr_ptr + 1)%FIFO_DEPTH ;
            wr_ack_ref = 1;
        end else if (trans.wr_en && full_ref) begin
            wr_ack_ref = 0;
            overflow_ref = 1;
        end
        
        if (trans.rd_en && !empty_ref) begin
            data_out_ref = mem[rd_ptr];
            rd_ptr = (rd_ptr + 1)%FIFO_DEPTH; 
            underflow_ref = 0;
        end else if (trans.rd_en && empty_ref) begin
            underflow_ref = 1;
        end
        else underflow_ref=0;
        
        case ({trans.wr_en, trans.rd_en})
            2'b10: begin  
                if (!full_ref)
                    count = count + 1;
            end
            2'b01: begin  // Read only
                if (!empty_ref)
                    count = count - 1;
            end
            2'b11: begin  
                if (full_ref)
                    count = count - 1;
                else if (empty_ref)
                    count = count + 1;
            end
        endcase

        if (count > FIFO_DEPTH)
            count = FIFO_DEPTH;
        else if (count < 0)
            count = 0;

        full_ref = (count == FIFO_DEPTH) ? 1 : 0;
        empty_ref = (count == 0) ? 1 : 0;
        almostfull_ref = (count == FIFO_DEPTH-1) ? 1 : 0;
        almostempty_ref = (count == 1) ? 1 : 0;
    end
endtask  
endclass 
endpackage