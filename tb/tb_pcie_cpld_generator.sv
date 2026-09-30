`timescale 1ns / 1ps

module tb_pcie_cpld_generator;

  logic         generate_cpld;

  logic [ 15:0] requester_id;
  logic [  7:0] tag;
  logic [ 31:0] address;
  logic [ 31:0] data;

  logic         tx_valid;
  logic [127:0] tx_tlp;

  // ------------------------------------------------------------
  // DUT
  // ------------------------------------------------------------
  pcie_cpld_generator dut (
      .generate_cpld(generate_cpld),

      .requester_id(requester_id),
      .tag         (tag),
      .address     (address),
      .data        (data),

      .tx_valid(tx_valid),
      .tx_tlp  (tx_tlp)
  );

  // ------------------------------------------------------------
  // Test
  // ------------------------------------------------------------
  initial begin

    generate_cpld = 1'b0;
    requester_id  = 16'h0100;
    tag           = 8'h05;
    address       = 32'h8000_0008;
    data          = 32'hDEAD_BEEF;

    #10;

    // --------------------------------------------------------
    // Generate CplD
    // --------------------------------------------------------
    generate_cpld = 1'b1;

    #1;

    // --------------------------------------------------------
    // Check valid
    // --------------------------------------------------------
    if (tx_valid) $display("PASS: CplD valid asserted");
    else $display("FAIL: CplD valid not asserted");

    // --------------------------------------------------------
    // DW0
    // Expected:
    // 4A000001
    // --------------------------------------------------------
    if (tx_tlp[127:96] == 32'h4A00_0001) $display("PASS: CplD DW0 = %h", tx_tlp[127:96]);
    else $display("FAIL: CplD DW0 = %h", tx_tlp[127:96]);

    // --------------------------------------------------------
    // DW1
    //
    // Completer ID = 0200
    // Status       = 000
    // BCM          = 0
    // Byte Count   = 004
    //
    // Expected = 02000004
    // --------------------------------------------------------
    if (tx_tlp[95:64] == 32'h0200_0004) $display("PASS: CplD DW1 = %h", tx_tlp[95:64]);
    else $display("FAIL: CplD DW1 = %h", tx_tlp[95:64]);

    // --------------------------------------------------------
    // DW2
    //
    // Requester ID = 0100
    // Tag         = 05
    // Lower Addr  = 08
    //
    // Expected = 01000508
    // --------------------------------------------------------
    if (tx_tlp[63:32] == 32'h0100_0508) $display("PASS: CplD DW2 = %h", tx_tlp[63:32]);
    else $display("FAIL: CplD DW2 = %h", tx_tlp[63:32]);

    // --------------------------------------------------------
    // DW3
    // --------------------------------------------------------
    if (tx_tlp[31:0] == 32'hDEAD_BEEF) $display("PASS: CplD data = DEADBEEF");
    else $display("FAIL: CplD data = %h", tx_tlp[31:0]);

    // --------------------------------------------------------
    // Full TLP
    // --------------------------------------------------------
    $display("");
    $display("Generated CplD TLP = %h", tx_tlp);

    $display("");
    $display("==============================================");
    $display("       CPLD GENERATOR TEST COMPLETE");
    $display("==============================================");

    $finish;

  end

endmodule
