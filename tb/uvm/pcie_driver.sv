`ifndef PCIE_DRIVER_SV
`define PCIE_DRIVER_SV

`include "uvm_macros.svh"

import uvm_pkg::*;

`include "pcie_transaction.sv"

class pcie_driver extends uvm_driver #(pcie_transaction);

  `uvm_component_utils(pcie_driver)

  virtual interface pcie_if vif;

  function new(string name = "pcie_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(virtual pcie_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "Virtual interface not found")
  endfunction

  virtual task run_phase(uvm_phase phase);

    pcie_transaction req;

    forever begin

      seq_item_port.get_next_item(req);

      drive_tlp(req);

      seq_item_port.item_done();

    end

  endtask

  virtual task drive_tlp(pcie_transaction req);

    logic [31:0] dw0;
    logic [31:0] dw1;
    logic [31:0] dw2;
    logic [31:0] dw3;

    // Wait until DUT reset is released
    wait (vif.rst_n === 1'b1);

    dw0 = 32'h0;
    dw1 = 32'h0;
    dw2 = req.address;
    dw3 = req.data;

    // DW0
    dw0[31:29] = req.tlp_fmt;
    dw0[28:24] = req.tlp_type;
    dw0[9:0] = req.tlp_length;

    // DW1
    dw1[31:16] = req.requester_id;
    dw1[15:8] = req.tag;
    dw1[7:4] = req.last_be;
    dw1[3:0] = req.first_be;

    @(negedge vif.clk);

    vif.rx_tlp   = {dw0, dw1, dw2, dw3};

    vif.rx_valid = 1'b1;

    @(negedge vif.clk);

    vif.rx_valid = 1'b0;
    vif.rx_tlp   = 128'h0;

  endtask
endclass
`endif
