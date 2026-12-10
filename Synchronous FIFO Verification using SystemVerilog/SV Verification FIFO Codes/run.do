vlib work
vlog +define+SIM  FIFO.sv FIFO_top.sv  +cover -covercells
vsim -c -voptargs=+acc work.FIFO_top -cover
add wave *
add wave -position insertpoint sim:/FIFO_top/fifo/*
add wave /FIFO_top/DUT/count_decrement_assert /FIFO_top/DUT/count_increment_assert /FIFO_top/DUT/overflow_assert /FIFO_top/DUT/rd_ptr_assert /FIFO_top/DUT/underflow_assert /FIFO_top/DUT/wr_ptr_assert /FIFO_top/DUT/write_assert
coverage save FIFO_top.ucdb -onexit 
run -all