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

logic  [max_fifo_addr:0] count_increment;
logic  [max_fifo_addr-1:0] wr_ptr__before ; 
logic  [max_fifo_addr-1:0] rd_ptr__before ;
logic  [max_fifo_addr:0] count_decrement;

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
assign count_increment = (!rst_n)? 0 : (count - 1) ;
assign wr_ptr__before = (!rst_n)? 0 : (wr_ptr - 1) ;
assign rd_ptr__before = (!rst_n)? 0 : (rd_ptr - 1) ;
assign count_decrement = (!rst_n)? 0 : (count + 1) ;

`ifdef SIM

property case1 ;
@(posedge clk) (!rst_n) |-> (overflow==0) && (wr_ack==0) && (underflow ==0)  && (count == 0) && (wr_ptr == 0) && (rd_ptr == 0) ;
endproperty

rst_n_assert : assert property (case1);
rst_n_cvg :cover property (case1);


property case2 ;
	disable iff (!rst_n)
@(posedge clk) (wr_en && (count < FIFO_DEPTH)) |=> (wr_ack==1) && (overflow == 0)  ;
endproperty

write_assert : assert property (case2);
write_cvg :cover property (case2);

property case3 ;
	disable iff (!rst_n)
@(posedge clk) (full && wr_en) |=> (overflow==1) ;
endproperty

overflow_assert : assert property (case3);
overflow_cvg :cover property (case3);

property case4 ;
	disable iff (!rst_n)
@(posedge clk) (rd_en && (count != 0)) |=> (underflow ==0) ;
endproperty

read_assert : assert property (case4);
read_cvg :cover property (case4);

property case5 ;
@(posedge clk) (empty && rd_en) |=> (underflow ==1) ;
endproperty

underflow_assert : assert property (case5);
underflow_cvg :cover property (case5);

property case6 ;
	disable iff (!rst_n)
@(posedge clk) ((wr_en && !rd_en && !full ) || (wr_en && rd_en && empty ) )|=> (count == count_increment + 1) ;
endproperty

count_increment_assert : assert property (case6);
count_increment_cvg :cover property (case6);

property case7 ;
	disable iff (!rst_n)
@(posedge clk) ((wr_en && rd_en && full ) || (!wr_en && rd_en && !empty ) )|=> (count == count_decrement - 1) ;
endproperty

count_decrement_assert : assert property (case7);
count_decrement_cvg :cover property (case7);

property case8 ;
@(posedge clk) (count == FIFO_DEPTH) |-> (full == 1) ;
endproperty

full_assert : assert property (case8);
full_cvg :cover property (case8);

property case9 ;
@(posedge clk) (count == (FIFO_DEPTH-1)) |-> (almostfull == 1) ;
endproperty

almost_full_assert : assert property (case9);
almost_full_cvg :cover property (case9);

property case10 ;
@(posedge clk) (count == 0) |-> ( empty == 1) ;
endproperty

empty_assert : assert property (case10);
empty_cvg :cover property (case10);

property case11 ;
@(posedge clk) (count == 1) |-> ( almostempty == 1) ;
endproperty

almost_empty_assert : assert property (case11);
almost_empty_cvg :cover property (case11);

property case12 ;
	disable iff (wr_ptr == 0)
@(posedge clk) (wr_en && (count < FIFO_DEPTH)) |=> ( wr_ptr == wr_ptr__before + 1 ) ;
endproperty

wr_ptr_assert : assert property (case12);
wr_ptr_cvg :cover property (case12);

property case13 ;
	disable iff (rd_ptr == 0)
@(posedge clk) (rd_en && (count != 0))  |=> ( rd_ptr == rd_ptr__before +1 ) ;
endproperty

rd_ptr_assert : assert property (case13);
rd_ptr_cvg :cover property (case13);

`endif

endmodule
