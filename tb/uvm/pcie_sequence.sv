`ifndef PCIE_SEQUENCE_SV
`define PCIE_SEQUENCE_SV

`include "uvm_macros.svh"

import uvm_pkg::*;

`include "pcie_transaction.sv"

class pcie_sequence extends uvm_sequence #(pcie_transaction);

  `uvm_object_utils(pcie_sequence)

  function new(string name = "pcie_sequence");
    super.new(name);
  endfunction

  virtual task body();

    pcie_transaction req;

    // =========================================
    // 1. Memory Write
    // =========================================

    req = pcie_transaction::type_id::create("mem_write");

    start_item(req);

    req.tlp_fmt      = 3'b010;
    req.tlp_type     = 5'b00000;
    req.tlp_length   = 10'd1;

    req.requester_id = 16'h0100;
    req.tag          = 8'h05;
    req.first_be     = 4'hF;
    req.last_be      = 4'h0;

    req.address      = 32'h8000_0008;
    req.data         = 32'hDEAD_BEEF;

    finish_item(req);


    // =========================================
    // 2. Memory Read
    // =========================================

    req = pcie_transaction::type_id::create("mem_read");

    start_item(req);

    req.tlp_fmt      = 3'b000;
    req.tlp_type     = 5'b00000;
    req.tlp_length   = 10'd1;

    req.requester_id = 16'h0100;
    req.tag          = 8'h05;
    req.first_be     = 4'hF;
    req.last_be      = 4'h0;

    req.address      = 32'h8000_0008;
    req.data         = 32'h0000_0000;

    finish_item(req);


    // =========================================
    // 3. Config Write
    // =========================================

    req = pcie_transaction::type_id::create("cfg_write");

    start_item(req);

    req.tlp_fmt      = 3'b010;
    req.tlp_type     = 5'b00100;
    req.tlp_length   = 10'd1;

    req.requester_id = 16'h0100;
    req.tag          = 8'h05;
    req.first_be     = 4'hF;
    req.last_be      = 4'h0;

    req.address      = 32'h0000_0004;
    req.data         = 32'h0000_0007;

    finish_item(req);


    // =========================================
    // 4. Config Read
    // =========================================

    req = pcie_transaction::type_id::create("cfg_read");

    start_item(req);

    req.tlp_fmt      = 3'b000;
    req.tlp_type     = 5'b00100;
    req.tlp_length   = 10'd1;

    req.requester_id = 16'h0100;
    req.tag          = 8'h05;
    req.first_be     = 4'hF;
    req.last_be      = 4'h0;

    req.address      = 32'h0000_0004;
    req.data         = 32'h0000_0000;

    finish_item(req);

    // Unsupported TLP
    req = pcie_transaction::type_id::create("unsupported_tlp");

    start_item(req);

    req.tlp_fmt      = 3'b000;
    req.tlp_type     = 5'b00101;  // Unsupported type
    req.tlp_length   = 10'd1;
    req.requester_id = 16'h0100;
    req.tag          = 8'h06;
    req.first_be     = 4'hF;
    req.last_be      = 4'h0;
    req.address      = 32'h8000_0010;
    req.data         = 32'h0000_0000;

    finish_item(req);
  endtask

endclass

`endif
