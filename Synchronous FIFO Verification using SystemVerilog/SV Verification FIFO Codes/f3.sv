package f3;
    import f1::*;
    import shared_pck::*;

    class FIFO_scoreboard;
   

        function void check_data(FIFO_transaction dut);
            reference_model(dut);

            if (dut.data_out != data_out_ref) begin
                error_count = error_count + 1'b1;
                $display("ERROR: Mismatch detected in FIFO data output at time = %t " , $time());
            end else begin
                correct_count = correct_count + 1'b1;
            end
        endfunction

  task reference_model( FIFO_transaction trans);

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

