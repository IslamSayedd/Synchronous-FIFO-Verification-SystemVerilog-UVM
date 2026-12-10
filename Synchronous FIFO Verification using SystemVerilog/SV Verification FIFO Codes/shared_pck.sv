package shared_pck ;

int error_count = 0;
int correct_count = 0;
logic test_finished = 0 ;

     parameter FIFO_WIDTH = 16;
        parameter FIFO_DEPTH = 8;
        localparam max_fifo_addr = $clog2(FIFO_DEPTH);
        logic wr_ack_ref , overflow_ref , underflow_ref , full_ref , empty_ref , almostempty_ref , almostfull_ref;
        logic [FIFO_WIDTH-1:0] data_out_ref; // Only focusing on data output
        reg [max_fifo_addr-1:0] wr_ptr ; 
        reg [max_fifo_addr-1:0] rd_ptr ;
        reg [max_fifo_addr:0] count;
        reg [FIFO_WIDTH-1:0] mem [FIFO_DEPTH-1:0];
        

endpackage