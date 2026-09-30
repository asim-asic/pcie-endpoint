`timescale 1ns / 1ps

module tb_pcie_tlp_cfg_write;

  logic         clk;
  logic         rst_n;

  logic         rx_valid;
  logic [127:0] rx_tlp;

  logic         cfg_rd_en;
  logic [ 11:0] cfg_rd_offset;
  logic [ 31:0] cfg_rd_data;

  logic         cfg_write_valid;

  // ------------------------------------------------------------
  // DUT
  // ------------------------------------------------------------
  pcie_tlp_cfg_write dut (
      .clk  (clk),
      .rst_n(rst_n),

      .rx_valid(rx_valid),
      .rx_tlp  (rx_tlp),

      .cfg_rd_en    (cfg_rd_en),
      .cfg_rd_offset(cfg_rd_offset),
      .cfg_rd_data  (cfg_rd_data),

      .cfg_write_valid(cfg_write_valid)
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

    rst_n         = 1'b0;
    rx_valid      = 1'b0;
    rx_tlp        = 128'h0;

    cfg_rd_en     = 1'b0;
    cfg_rd_offset = 12'h000;

    // --------------------------------------------------------
    // Reset
    // --------------------------------------------------------
    #12;
    rst_n = 1'b1;

    // ========================================================
    // Config Write Type 0
    //
    // DW0 = 44000001
    // Fmt    = 010
    // Type   = 00100
    // Length = 1
    //
    // DW1 = 0100050F
    // Requester ID = 0100
    // Tag         = 05
    //
    // DW2 = 00000004
    // Config offset = 0x04
    //
    // DW3 = 00000007
    // Data
    // ========================================================

    @(negedge clk);

    rx_tlp[127:96] = 32'h4400_0001;
    rx_tlp[95:64] = 32'h0100_050F;
    rx_tlp[63:32] = 32'h0000_0004;
    rx_tlp[31:0] = 32'h0000_0007;

    rx_valid = 1'b1;

    #1;

    // --------------------------------------------------------
    // Check Config Write recognition
    // --------------------------------------------------------
    if (cfg_write_valid) $display("PASS: Config Write TLP recognized");
    else $display("FAIL: Config Write TLP not recognized");

    // --------------------------------------------------------
    // Write occurs at rising edge
    // --------------------------------------------------------
    @(posedge clk);

    #1;

    rx_valid      = 1'b0;

    // ========================================================
    // Read back register 0x04
    // ========================================================

    cfg_rd_offset = 12'h004;
    cfg_rd_en     = 1'b1;

    #1;

    if (cfg_rd_data == 32'h0000_0007) $display("PASS: Config Write updated 0x04");
    else $display("FAIL: Config register = %h", cfg_rd_data);

    // ========================================================
    // Verify Vendor/Device ID is unchanged
    // ========================================================

    cfg_rd_offset = 12'h000;

    #1;

    if (cfg_rd_data == 32'h5678_1234) $display("PASS: Vendor/Device ID unchanged");
    else $display("FAIL: Vendor/Device ID = %h", cfg_rd_data);

    cfg_rd_en = 1'b0;

    // --------------------------------------------------------
    // Final
    // --------------------------------------------------------
    $display("");
    $display("==============================================");
    $display("      CONFIG WRITE TLP TEST COMPLETE");
    $display("==============================================");

    $finish;

  end

endmodule
