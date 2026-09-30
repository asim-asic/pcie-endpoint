`ifndef PCIE_AGENT_SV
`define PCIE_AGENT_SV

`include "uvm_macros.svh"

import uvm_pkg::*;

`include "pcie_transaction.sv"
`include "pcie_sequencer.sv"
`include "pcie_driver.sv"
`include "pcie_monitor.sv"

class pcie_agent extends uvm_agent;

  `uvm_component_utils(pcie_agent)

  pcie_sequencer sequencer;
  pcie_driver    driver;
  pcie_monitor   monitor;

  function new(string name = "pcie_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);

    super.build_phase(phase);

    sequencer = pcie_sequencer::type_id::create("sequencer", this);

    driver = pcie_driver::type_id::create("driver", this);

    monitor = pcie_monitor::type_id::create("monitor", this);

  endfunction

  virtual function void connect_phase(uvm_phase phase);

    super.connect_phase(phase);

    driver.seq_item_port.connect(sequencer.seq_item_export);

  endfunction

endclass
`endif
