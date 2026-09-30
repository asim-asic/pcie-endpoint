`ifndef PCIE_TRANSACTION_SV
`define PCIE_TRANSACTION_SV

`include "uvm_macros.svh"

import uvm_pkg::*;

class pcie_transaction extends uvm_sequence_item;

  rand bit [ 2:0] tlp_fmt;
  rand bit [ 4:0] tlp_type;
  rand bit [ 9:0] tlp_length;

  rand bit [15:0] requester_id;
  rand bit [ 7:0] tag;
  rand bit [ 3:0] first_be;
  rand bit [ 3:0] last_be;

  rand bit [31:0] address;
  rand bit [31:0] data;

  bit is_tx;

  `uvm_object_utils(pcie_transaction)

  function new(string name = "pcie_transaction");
    super.new(name);
  endfunction

endclass

`endif
