package enviroment;

import agent_pck::*;
import scoreboard_pck::*;
import cvg_pck::*;															
import uvm_pkg::*;
`include "uvm_macros.svh"

class fifo_env extends uvm_env;
`uvm_component_utils (fifo_env)

fifo_agent agt ;
fifo_scoreboard sb;
fifo_coverage cvg ;

function new ( string name = "fifo_env" , uvm_component parent = null  );
	super.new(name, parent );
endfunction

function void build_phase( uvm_phase phase );
super.build_phase (phase);
agt = fifo_agent::type_id::create("agt" , this);
sb = fifo_scoreboard::type_id::create("sb" , this);
cvg = fifo_coverage::type_id::create("cvg" , this);
endfunction

function void connect_phase(uvm_phase phase );
	agt.agt_ap.connect(sb.sb_export);
	agt.agt_ap.connect(cvg.cov_export);
endfunction

endclass
endpackage
