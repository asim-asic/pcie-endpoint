`timescale 1ns / 1ps

module tb_pcie_endpoint_transaction;

  logic         clk;
  logic         rst_n;

  logic         rx_valid;
  logic [127:0] rx_tlp;

  logic         tx_valid;
  logic [127:0] tx_tlp;

  // ------------------------------------------------------------
  // DUT
  // ------------------------------------------------------------
  pcie_endpoint_transaction dut (
      .clk  (clk),
      .rst_n(rst_n),

      .rx_valid(rx_valid),
      .rx_tlp  (rx_tlp),

      .tx_valid(tx_valid),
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

    rst_n    = 1'b0;
    rx_valid = 1'b0;
    rx_tlp   = 128'h0;

    // --------------------------------------------------------
    // Reset
    // --------------------------------------------------------
    #12;
    rst_n = 1'b1;

    // ========================================================
    // STEP 1
    // Memory Write:
    //
    // Address = 80000008
    // Data    = DEADBEEF
    // ========================================================

    @(negedge clk);

    rx_tlp[127:96] = 32'h4000_0001;
    rx_tlp[95:64] = 32'h0100_050F;
    rx_tlp[63:32] = 32'h8000_0008;
    rx_tlp[31:0] = 32'hDEAD_BEEF;

    rx_valid = 1'b1;

    #1;

    if (dut.mem_write_valid) $display("PASS: Memory Write recognized");
    else $display("FAIL: Memory Write not recognized");

    if (dut.bar0_hit) $display("PASS: Write address hits BAR0");
    else $display("FAIL: Write address missed BAR0");

    // Register write occurs here
    @(posedge clk);

    #1;

    rx_valid = 1'b0;

    // ========================================================
    // STEP 2
    // Memory Read:
    //
    // Address      = 80000008
    // Requester ID = 0100
    // Tag          = 05
    // ========================================================

    @(negedge clk);

    rx_tlp[127:96] = 32'h0000_0001;
    rx_tlp[95:64] = 32'h0100_050F;
    rx_tlp[63:32] = 32'h8000_0008;
    rx_tlp[31:0] = 32'h0000_0000;

    rx_valid = 1'b1;

    #1;

    // --------------------------------------------------------
    // Check MRd recognition
    // --------------------------------------------------------
    if (dut.mem_read_valid) $display("PASS: Memory Read recognized");
    else $display("FAIL: Memory Read not recognized");

    // --------------------------------------------------------
    // Check BAR0
    // --------------------------------------------------------
    if (dut.bar0_hit) $display("PASS: Read address hits BAR0");
    else $display("FAIL: Read address missed BAR0");

    // --------------------------------------------------------
    // Check register data
    // --------------------------------------------------------
    if (dut.rd_data == 32'hDEAD_BEEF) $display("PASS: Register Bank returned DEADBEEF");
    else $display("FAIL: Register Bank returned %h", dut.rd_data);

    // --------------------------------------------------------
    // Check CplD valid
    // --------------------------------------------------------
    if (tx_valid) $display("PASS: CplD generated");
    else $display("FAIL: CplD not generated");

    // ========================================================
    // STEP 3
    // Verify complete CplD
    // ========================================================

    // DW0
    if (tx_tlp[127:96] == 32'h4A00_0001) $display("PASS: CplD DW0 = %h", tx_tlp[127:96]);
    else $display("FAIL: CplD DW0 = %h", tx_tlp[127:96]);

    // DW1
    if (tx_tlp[95:64] == 32'h0200_0004) $display("PASS: CplD DW1 = %h", tx_tlp[95:64]);
    else $display("FAIL: CplD DW1 = %h", tx_tlp[95:64]);

    // DW2
    if (tx_tlp[63:32] == 32'h0100_0508) $display("PASS: CplD DW2 = %h", tx_tlp[63:32]);
    else $display("FAIL: CplD DW2 = %h", tx_tlp[63:32]);

    // DW3
    if (tx_tlp[31:0] == 32'hDEAD_BEEF) $display("PASS: CplD data = DEADBEEF");
    else $display("FAIL: CplD data = %h", tx_tlp[31:0]);

    // --------------------------------------------------------
    // Full TLP
    // --------------------------------------------------------
    $display("");
    $display("Generated CplD TLP = %h", tx_tlp);

    rx_valid = 1'b0;

    // --------------------------------------------------------
    // Final
    // --------------------------------------------------------
    $display("");
    $display("================================================");
    $display("   FULL MRd -> CplD TRANSACTION TEST COMPLETE");
    $display("================================================");

    $finish;

  end

endmodule
