package agent_pck ;               
	    import sequencer::*;
	    import driver_pck::*;
	    import monitor_pck::*;
		import sequence_item::*;
		import config_pck::*;
		import uvm_pkg::*;	
`include "uvm_macros.svh"

class fifo_agent extends uvm_agent;
`uvm_component_utils(fifo_agent)
	my_sequencer sqr;
	fifo_driver drv;
	fifo_monitor monitor;
	fifo_config_obj config_test;
	uvm_analysis_port #( fifo_seq_item ) agt_ap;

function new(string name ="fifo_agent",uvm_component parent=null);
	super.new(name,parent);
endfunction 

function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	if(!uvm_config_db#( fifo_config_obj )::get(this, "", "CFG", config_test ))begin
		`uvm_fatal("build_phase","Unable to get configuration object")
	end
	sqr=my_sequencer::type_id::create("sqr",this);
	drv=fifo_driver::type_id::create("drv",this);
	monitor=fifo_monitor::type_id::create("monitor",this);
	agt_ap = new ("agt_ap" , this);
endfunction 

function void connect_phase(uvm_phase phase);
	drv.fifo_vif =config_test.fifo_config_vif;
	monitor.fifo_vif =config_test.fifo_config_vif;
	drv.seq_item_port.connect(sqr.seq_item_export);
	monitor.mon_ap.connect(agt_ap);
endfunction 
endclass
endpackage
