`timescale 1ns / 1ps

module tb_pcie_tlp_mem_access;

  logic         clk;
  logic         rst_n;

  logic         rx_valid;
  logic [127:0] rx_tlp;

  logic [ 31:0] rd_data;

  logic         mem_write_valid;
  logic         mem_read_valid;
  logic         bar0_hit;

  // ------------------------------------------------------------
  // DUT
  // ------------------------------------------------------------
  pcie_tlp_mem_access dut (
      .clk  (clk),
      .rst_n(rst_n),

      .rx_valid(rx_valid),
      .rx_tlp  (rx_tlp),

      .rd_data(rd_data),

      .mem_write_valid(mem_write_valid),
      .mem_read_valid (mem_read_valid),
      .bar0_hit       (bar0_hit)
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
    // STEP 1: MEMORY WRITE
    //
    // Address = 0x80000008
    // Data    = 0xDEADBEEF
    // ========================================================

    @(negedge clk);

    rx_tlp[127:96] = 32'h4000_0001;
    rx_tlp[95:64] = 32'h0100_050F;
    rx_tlp[63:32] = 32'h8000_0008;
    rx_tlp[31:0] = 32'hDEAD_BEEF;

    rx_valid = 1'b1;

    #1;

    if (mem_write_valid) $display("PASS: Memory Write recognized");
    else $display("FAIL: Memory Write not recognized");

    if (bar0_hit) $display("PASS: Write address hits BAR0");
    else $display("FAIL: Write address missed BAR0");

    // Register write happens at clock edge
    @(posedge clk);

    #1;

    rx_valid = 1'b0;

    // ========================================================
    // STEP 2: MEMORY READ
    //
    // Address = 0x80000008
    // Expected data = DEADBEEF
    // ========================================================

    @(negedge clk);

    rx_tlp[127:96] = 32'h0000_0001;
    rx_tlp[95:64] = 32'h0100_050F;
    rx_tlp[63:32] = 32'h8000_0008;
    rx_tlp[31:0] = 32'h0000_0000;

    rx_valid = 1'b1;

    #1;

    if (mem_read_valid) $display("PASS: Memory Read recognized");
    else $display("FAIL: Memory Read not recognized");

    if (bar0_hit) $display("PASS: Read address hits BAR0");
    else $display("FAIL: Read address missed BAR0");

    if (rd_data == 32'hDEAD_BEEF) $display("PASS: Memory Read returned DEADBEEF");
    else $display("FAIL: Memory Read returned %h", rd_data);

    rx_valid = 1'b0;

    // ========================================================
    // STEP 3: READ CONTROL
    // ========================================================

    @(negedge clk);

    rx_tlp[127:96] = 32'h0000_0001;
    rx_tlp[95:64] = 32'h0100_050F;
    rx_tlp[63:32] = 32'h8000_0000;
    rx_tlp[31:0] = 32'h0000_0000;

    rx_valid = 1'b1;

    #1;

    if (rd_data == 32'h0000_0000) $display("PASS: CONTROL initially zero");
    else $display("FAIL: CONTROL returned %h", rd_data);

    rx_valid = 1'b0;

    // ========================================================
    // FINAL
    // ========================================================

    $display("");
    $display("==============================================");
    $display("      TLP MEMORY ACCESS TEST COMPLETE");
    $display("==============================================");

    $finish;

  end

endmodule
