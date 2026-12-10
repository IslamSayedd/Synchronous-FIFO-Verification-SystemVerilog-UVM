module FIFO( FIFO_interface.DUT fifo );

parameter FIFO_WIDTH = 16;
parameter FIFO_DEPTH = 8;
logic [FIFO_WIDTH-1:0] data_in;
logic clk, rst_n, wr_en, rd_en;
logic [FIFO_WIDTH-1:0] data_out;
logic wr_ack, overflow , underflow ;
logic full, empty, almostfull, almostempty;

 
localparam max_fifo_addr = $clog2(FIFO_DEPTH);

reg [FIFO_WIDTH-1:0] mem [FIFO_DEPTH-1:0];

reg [max_fifo_addr-1:0] wr_ptr = 0 ; 
reg [max_fifo_addr-1:0] rd_ptr = 0 ;
reg [max_fifo_addr:0] count = 0;

assign clk=fifo.clk;
assign data_in=fifo.data_in;
assign rst_n=fifo.rst_n;
assign wr_en=fifo.wr_en;
assign rd_en=fifo.rd_en;
assign fifo.data_out=data_out;
assign fifo.wr_ack=wr_ack;
assign fifo.overflow=overflow;
assign fifo.full=full;
assign fifo.empty=empty;
assign fifo.almostfull=almostfull;
assign fifo.almostempty=almostempty;
assign fifo.underflow=underflow;
assign fifo.count = count;
assign fifo.wr_ptr = wr_ptr;
assign fifo.rd_ptr = rd_ptr;

always @(posedge clk or negedge rst_n) begin
	if (!rst_n) begin
		wr_ptr <= 0;
		overflow <= 0;  //fix
		wr_ack <= 0;  //fix
	end
	else if (wr_en && (count < FIFO_DEPTH)) begin
		mem[wr_ptr] <= data_in;
		wr_ack <= 1;
		wr_ptr = (wr_ptr + 1)%FIFO_DEPTH; //fix
		overflow <= 0; //fix
	end
	else begin 
		wr_ack <= 0; 
		if (full && wr_en) //fix
			overflow <= 1;
		else
			overflow <= 0;
	end
end

always @(posedge clk or negedge rst_n) begin
	if (!rst_n) begin
		rd_ptr <= 0;
		underflow <=0 ; //fix
	end
	else if (rd_en && (count != 0)) begin
		data_out <= mem[rd_ptr];
		rd_ptr = (rd_ptr + 1)%FIFO_DEPTH;  //fix
		underflow <=0 ; //fix
	end
	else begin 
		if (empty && rd_en) //fix
			underflow <= 1;
		else
			underflow <= 0;
	end
end

always @(posedge clk or negedge rst_n) begin
	if (!rst_n) begin
		count <= 0;
	end
	else begin
		if	( ({wr_en, rd_en} == 2'b10) && (!full)) 
			count <= count + 1;
		else if ( ({wr_en, rd_en} == 2'b01) && (!empty))
			count <= count - 1;
		else if ( ({wr_en, rd_en} == 2'b11) && (full)) //fix
			count <= count - 1;
		else if ( ({wr_en, rd_en} == 2'b11) && (empty)) //fix
			count <= count + 1;
	end
end

assign full = (count == FIFO_DEPTH)? 1 : 0;
assign empty = (count == 0)? 1 : 0;
assign almostfull = (count == FIFO_DEPTH-1)? 1 : 0; //fix
assign almostempty = (count == 1)? 1 : 0;


endmodule
