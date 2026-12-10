package f1;

class FIFO_transaction;
    parameter FIFO_WIDTH = 16;
    parameter FIFO_DEPTH = 8;

    rand logic [FIFO_WIDTH-1:0] data_in ;
    rand logic  wr_en ;
    rand logic rd_en ;
    rand logic rst_n;
    logic [FIFO_WIDTH-1:0] data_out;
    logic wr_ack, overflow ;
    logic full, empty, almostfull, almostempty, underflow;

    int RD_EN_ON_DIST;
    int WR_EN_ON_DIST;

    function new(int rd_default = 30, int wr_default = 70);
        this.RD_EN_ON_DIST = rd_default;
        this.WR_EN_ON_DIST = wr_default;
    endfunction

    constraint x1 {
        rst_n dist { 0:/3 , 1:/97 };
        wr_en dist { 1:/WR_EN_ON_DIST , 0:/ (100 - WR_EN_ON_DIST) };
        rd_en dist { 1:/RD_EN_ON_DIST , 0:/ (100 - RD_EN_ON_DIST) };
    }

    constraint c1 {

  if (rst_n==0){
     wr_en==0 ;
     rd_en==0 ;
  }    
    }

endclass
endpackage
