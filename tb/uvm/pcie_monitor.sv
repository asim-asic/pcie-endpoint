`ifndef PCIE_MONITOR_SV
`define PCIE_MONITOR_SV

`include "uvm_macros.svh"

import uvm_pkg::*;

`include "pcie_transaction.sv"

class pcie_monitor extends uvm_monitor;

  `uvm_component_utils(pcie_monitor)

  virtual pcie_if vif;

  uvm_analysis_port #(pcie_transaction) analysis_port;

  function new(string name = "pcie_monitor", uvm_component parent = null);
    super.new(name, parent);

    analysis_port = new("analysis_port", this);
  endfunction

  virtual function void build_phase(uvm_phase phase);

    super.build_phase(phase);

    if (!uvm_config_db#(virtual pcie_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "Virtual interface not found")

  endfunction

  virtual task run_phase(uvm_phase phase);

    pcie_transaction tr;

    forever begin

      @(posedge vif.clk);
      #1;

      // -----------------------------
      // RX request monitoring
      // -----------------------------
      if (vif.rx_valid && vif.rx_ready) begin

        tr              = pcie_transaction::type_id::create("rx_tr");

        tr.is_tx        = 1'b0;

        tr.tlp_fmt      = vif.rx_tlp[127:125];
        tr.tlp_type     = vif.rx_tlp[124:120];
        tr.tlp_length   = vif.rx_tlp[105:96];

        tr.requester_id = vif.rx_tlp[95:80];
        tr.tag          = vif.rx_tlp[79:72];
        tr.last_be      = vif.rx_tlp[71:68];
        tr.first_be     = vif.rx_tlp[67:64];

        tr.address      = vif.rx_tlp[63:32];
        tr.data         = vif.rx_tlp[31:0];

        analysis_port.write(tr);

      end

      // -----------------------------
      // TX completion monitoring
      // -----------------------------
      if (vif.tx_valid && vif.tx_ready) begin

        tr              = pcie_transaction::type_id::create("tx_tr");

        tr.is_tx        = 1'b1;

        tr.tlp_fmt      = vif.tx_tlp[127:125];
        tr.tlp_type     = vif.tx_tlp[124:120];
        tr.tlp_length   = vif.tx_tlp[105:96];

        tr.requester_id = vif.tx_tlp[95:80];
        tr.tag          = vif.tx_tlp[79:72];
        tr.last_be      = vif.tx_tlp[71:68];
        tr.first_be     = vif.tx_tlp[67:64];

        tr.address      = vif.tx_tlp[63:32];
        tr.data         = vif.tx_tlp[31:0];

        analysis_port.write(tr);

      end

    end

  endtask

endclass

`endif
