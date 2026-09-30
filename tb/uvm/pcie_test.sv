`ifndef PCIE_TEST_SV
`define PCIE_TEST_SV

`include "uvm_macros.svh"

import uvm_pkg::*;

`include "pcie_env.sv"
`include "pcie_sequence.sv"

class pcie_test extends uvm_test;

  `uvm_component_utils(pcie_test)

  pcie_env      env;
  pcie_sequence seq;

  function new(string name = "pcie_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);

    super.build_phase(phase);

    env = pcie_env::type_id::create("env", this);

  endfunction

  virtual task run_phase(uvm_phase phase);

    phase.raise_objection(this);

    seq = pcie_sequence::type_id::create("seq");

    seq.start(env.agent.sequencer);

    phase.drop_objection(this);

  endtask

endclass

`endif
