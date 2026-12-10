package f2;
import f1::*;

class FIFO_coverage;
    
    FIFO_transaction f = new ;

    covergroup fifo_cvg ;
       
        wr_cp : coverpoint f.wr_en {
            bins low_wr_en =  {0};
            bins high_wr_en = {1};
        }
        
        rd_cp : coverpoint f.rd_en {
            bins low_rd_en =  {0};
            bins high_rd_en = {1};
        }

        wr_ack_cp : coverpoint f.wr_ack {
            bins low_wr_ack =  {0};
            bins high_wr_ack = {1};
        }
        
        overflow_cp : coverpoint f.overflow{
            bins low_overflow =  {0};
            bins high_overflow= {1};
        }

        empty_cp : coverpoint f.empty {
            bins low_empty =  {0};
            bins high_empty = {1};
        }
        
        full_cp : coverpoint f.full{
            bins low_full =  {0};
            bins high_full = {1};
        }

        underflow_cp : coverpoint f.underflow {
            bins low_underflow =  {0};
            bins high_underflow = {1};
        }
        
        almost_empty_cp : coverpoint f.almostempty{
            bins low_almostempty =  {0};
            bins high_almostempty = {1};
        }

           almost_full_cp : coverpoint f.almostfull{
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

    function new();
        fifo_cvg = new();
    endfunction


    function void sample_data(FIFO_transaction F_txn);
        this.f = F_txn;
        fifo_cvg.sample();
    endfunction
endclass

endpackage
