`timescale 1ns/1ps

`include "uvm_macros.svh"

import uvm_pkg::*;

`include "pcie_if.sv"
`include "pcie_transaction.sv"
`include "pcie_sequencer.sv"
`include "pcie_driver.sv"
`include "pcie_monitor.sv"
`include "pcie_scoreboard.sv"
`include "pcie_agent.sv"
`include "pcie_env.sv"
`include "pcie_sequence.sv"
`include "pcie_test.sv"

module tb_pcie_uvm;

    logic clk;

    pcie_if pcie_vif(clk);

    pcie_endpoint_top dut (
        .clk      (clk),
        .rst_n    (pcie_vif.rst_n),

        .rx_valid (pcie_vif.rx_valid),
        .rx_ready (pcie_vif.rx_ready),
        .rx_tlp   (pcie_vif.rx_tlp),

        .tx_valid (pcie_vif.tx_valid),
        .tx_ready (pcie_vif.tx_ready),
        .tx_tlp   (pcie_vif.tx_tlp)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin

        pcie_vif.rst_n    = 1'b0;
        pcie_vif.rx_valid = 1'b0;
        pcie_vif.rx_tlp   = 128'h0;
        pcie_vif.tx_ready = 1'b1;

        repeat (2) @(posedge clk);

        pcie_vif.rst_n = 1'b1;

    end

    initial begin

        uvm_config_db#(virtual pcie_if)::set(
            null,
            "*",
            "vif",
            pcie_vif
        );

        run_test("pcie_test");

    end

endmodule
