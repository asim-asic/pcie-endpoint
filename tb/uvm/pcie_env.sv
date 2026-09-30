`ifndef PCIE_ENV_SV
`define PCIE_ENV_SV

`include "uvm_macros.svh"

import uvm_pkg::*;

`include "pcie_agent.sv"
`include "pcie_scoreboard.sv"

class pcie_env extends uvm_env;

  `uvm_component_utils(pcie_env)

  pcie_agent      agent;
  pcie_scoreboard scoreboard;

  function new(string name = "pcie_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);

    super.build_phase(phase);

    agent = pcie_agent::type_id::create("agent", this);

    scoreboard = pcie_scoreboard::type_id::create("scoreboard", this);

  endfunction

  virtual function void connect_phase(uvm_phase phase);

    super.connect_phase(phase);

    agent.monitor.analysis_port.connect(scoreboard.analysis_export);

  endfunction

endclass

`endif
