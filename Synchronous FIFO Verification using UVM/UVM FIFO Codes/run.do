vlib work
vlog -f src_files.list
vsim -voptargs=+acc work.FIFO_top -classdebug -uvmcontrol=all
add wave -position insertpoint sim:/FIFO_top/fifo/*
add wave -position insertpoint sim:/shared_pck/*
coverage save FIFO_top.ucdb -onexit 
run -all
