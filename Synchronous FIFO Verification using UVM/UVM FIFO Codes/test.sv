package test ;        
	import enviroment::*;
	import config_pck::*;
	import sequence_pck::*;
	import sequencer::*;
	import uvm_pkg::*;
`include "uvm_macros.svh"

class fifo_test extends uvm_test;
`uvm_component_utils (fifo_test)

fifo_env env;
fifo_config_obj config_test ;
virtual FIFO_interface fifo_vif ;

fifo_main_write_only_sequence write_seq ;
fifo_main_read_only_sequence read_seq ;
fifo_main_read_write_sequence read_write_seq ;
fifo_reset_sequence reset_seq;

function new ( string name = "fifo_test" , uvm_component parent = null );
	super.new(name, parent );
endfunction

function void build_phase( uvm_phase phase );
super.build_phase (phase);
env = fifo_env ::type_id :: create ( "env" , this);
config_test = fifo_config_obj ::type_id :: create ( "config_test" , this);
write_seq=fifo_main_write_only_sequence ::type_id::create("write_seq");
read_seq=fifo_main_read_only_sequence ::type_id::create("read_seq");
read_write_seq= fifo_main_read_write_sequence ::type_id::create("read_write_seq");
reset_seq= fifo_reset_sequence ::type_id::create("reset_seq");

if ( !uvm_config_db#( virtual FIFO_interface )::get(this, "", "fifo", config_test.fifo_config_vif ))
	`uvm_fatal ( "build phase" , " Driver unable to get configuration object" )
uvm_config_db#( fifo_config_obj )::set(this, "*", "CFG", config_test);
endfunction

 task run_phase(uvm_phase phase);
    super.run_phase(phase);
    phase.raise_objection(this);

    `uvm_info ("run_phase" , "reset asserted" , UVM_LOW)
    reset_seq.start(env.agt.sqr);
    `uvm_info ("run_phase" , "reset DEasserted" , UVM_LOW)

    `uvm_info ("run_phase" , "write_only" , UVM_LOW)
    write_seq.start(env.agt.sqr);
    `uvm_info ("run_phase" , "write_only_end" , UVM_LOW)

    `uvm_info ("run_phase" , "read_only" , UVM_LOW)
    read_seq.start(env.agt.sqr);
     `uvm_info ("run_phase" , "read_only_end" , UVM_LOW)

    `uvm_info ("run_phase" , " both read_write" , UVM_LOW)
    read_write_seq.start(env.agt.sqr);
  
    `uvm_info ("run_phase" , "STIMULUS END" , UVM_LOW)

    phase.drop_objection(this);
    
 endtask

endclass
endpackage