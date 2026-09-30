`timescale 1ns / 1ps

module tb_pcie_endpoint_top;

  logic         clk;
  logic         rst_n;

  logic         rx_valid;
  logic         rx_ready;
  logic [127:0] rx_tlp;

  logic         tx_valid;
  logic         tx_ready;
  logic [127:0] tx_tlp;

  // ------------------------------------------------------------
  // DUT
  // ------------------------------------------------------------

  pcie_endpoint_top dut (
      .clk  (clk),
      .rst_n(rst_n),

      .rx_valid(rx_valid),
      .rx_ready(rx_ready),
      .rx_tlp  (rx_tlp),

      .tx_valid(tx_valid),
      .tx_ready(tx_ready),
      .tx_tlp  (tx_tlp)
  );

  // ------------------------------------------------------------
  // Clock
  // ------------------------------------------------------------

  initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;
  end

  // ------------------------------------------------------------
  // Test
  // ------------------------------------------------------------

  initial begin
    $dumpfile("endpoint_top.vcd");
    $dumpvars(0, tb_pcie_endpoint_top);


    rst_n    = 1'b0;
    rx_valid = 1'b0;
    rx_tlp   = 128'h0;
    tx_ready = 1'b1;

    #12;
    rst_n = 1'b1;

    // ========================================================
    // TEST 1
    // Memory Write
    //
    // 0x80000008 = DEADBEEF
    // ========================================================

    @(negedge clk);

    rx_tlp[127:96] = 32'h4000_0001;
    rx_tlp[95:64] = 32'h0100_050F;
    rx_tlp[63:32] = 32'h8000_0008;
    rx_tlp[31:0] = 32'hDEAD_BEEF;

    rx_valid = 1'b1;

    #1;

    if (rx_ready) $display("PASS: Endpoint ready for Memory Write");
    else $display("FAIL: Endpoint not ready");

    @(posedge clk);

    #1;
    rx_valid = 1'b0;

    $display("PASS: Memory Write transaction sent");

    // ========================================================
    // TEST 2
    // Memory Read
    // ========================================================

    @(negedge clk);

    rx_tlp[127:96] = 32'h0000_0001;
    rx_tlp[95:64] = 32'h0100_050F;
    rx_tlp[63:32] = 32'h8000_0008;
    rx_tlp[31:0] = 32'h0000_0000;

    rx_valid = 1'b1;

    #1;

    if (tx_valid) $display("PASS: Memory Read generated CplD");
    else $display("FAIL: Memory Read CplD not generated");

    if (tx_tlp[31:0] == 32'hDEAD_BEEF) $display("PASS: Memory CplD data = DEADBEEF");
    else $display("FAIL: Memory CplD data = %h", tx_tlp[31:0]);

    if (tx_tlp[63:32] == 32'h0100_0508) $display("PASS: Memory CplD requester/tag/address");
    else $display("FAIL: Memory CplD DW2 = %h", tx_tlp[63:32]);

    rx_valid = 1'b0;

    // ========================================================
    // TEST 3
    // Config Write
    //
    // 0x04 = 00000007
    // ========================================================

    @(negedge clk);

    rx_tlp[127:96] = 32'h4400_0001;
    rx_tlp[95:64] = 32'h0100_050F;
    rx_tlp[63:32] = 32'h0000_0004;
    rx_tlp[31:0] = 32'h0000_0007;

    rx_valid = 1'b1;

    #1;

    @(posedge clk);

    #1;
    rx_valid = 1'b0;

    $display("PASS: Config Write transaction sent");

    // ========================================================
    // TEST 4
    // Config Read
    //
    // Expected = 00000007
    // ========================================================

    @(negedge clk);

    rx_tlp[127:96] = 32'h0400_0001;
    rx_tlp[95:64] = 32'h0100_050F;
    rx_tlp[63:32] = 32'h0000_0004;
    rx_tlp[31:0] = 32'h0000_0000;

    rx_valid = 1'b1;

    #1;

    if (tx_valid) $display("PASS: Config Read generated CplD");
    else $display("FAIL: Config Read CplD not generated");

    if (tx_tlp[31:0] == 32'h0000_0007) $display("PASS: Config Read returned 00000007");
    else $display("FAIL: Config Read returned %h", tx_tlp[31:0]);

    // ========================================================
    // TEST 5
    // Vendor/Device ID
    // ========================================================

    rx_tlp[63:32] = 32'h0000_0000;

    #1;

    if (tx_tlp[31:0] == 32'h5678_1234) $display("PASS: Vendor/Device ID = 56781234");
    else $display("FAIL: Vendor/Device ID = %h", tx_tlp[31:0]);

    rx_valid = 1'b0;

    // ========================================================
    // FINAL
    // ========================================================

    $display("");
    $display("================================================");
    $display("       PCIe ENDPOINT TOP-LEVEL TEST COMPLETE");
    $display("================================================");

    $finish;

  end

endmodule
