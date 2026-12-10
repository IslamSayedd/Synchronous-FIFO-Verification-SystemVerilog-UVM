interface FIFO_interface (clk);
input clk;
parameter FIFO_WIDTH = 16;
parameter FIFO_DEPTH = 8;
logic [FIFO_WIDTH-1:0] data_in;
logic rst_n;
logic wr_en ;
logic rd_en;
logic [FIFO_WIDTH-1:0] data_out;
logic wr_ack ;
logic overflow ;
logic full ;
logic empty ;
logic almostfull ;
logic almostempty;
logic underflow  ;

localparam max_fifo_addr = $clog2(FIFO_DEPTH);

reg [FIFO_WIDTH-1:0] mem [FIFO_DEPTH-1:0];
reg [max_fifo_addr:0] count ;
reg [max_fifo_addr-1:0] wr_ptr  ; 
reg [max_fifo_addr-1:0] rd_ptr  ;


modport DUT (input data_in, rst_n, wr_en, rd_en , clk , output data_out, wr_ack, overflow, full, empty, almostfull, almostempty, underflow , count , wr_ptr , rd_ptr);
modport SVA (input data_in, rst_n, wr_en, rd_en , clk ,data_out, wr_ack, overflow, full, empty, almostfull, almostempty, underflow , count , wr_ptr , rd_ptr);

endinterface