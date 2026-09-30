`timescale 1ns / 1ps

module tb_pcie_config_write;

  logic        clk;
  logic        rst_n;

  logic        cfg_wr_en;
  logic [11:0] cfg_wr_offset;
  logic [31:0] cfg_wr_data;

  logic        cfg_rd_en;
  logic [11:0] cfg_rd_offset;
  logic [31:0] cfg_rd_data;

  // ------------------------------------------------------------
  // DUT
  // ------------------------------------------------------------
  pcie_config_space dut (
      .clk  (clk),
      .rst_n(rst_n),

      .cfg_wr_en    (cfg_wr_en),
      .cfg_wr_offset(cfg_wr_offset),
      .cfg_wr_data  (cfg_wr_data),

      .cfg_rd_en    (cfg_rd_en),
      .cfg_rd_offset(cfg_rd_offset),
      .cfg_rd_data  (cfg_rd_data)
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

    cfg_wr_en     = 1'b0;
    cfg_wr_offset = 12'h000;
    cfg_wr_data   = 32'h0000_0000;

    cfg_rd_en     = 1'b0;
    cfg_rd_offset = 12'h000;

    // --------------------------------------------------------
    // Reset
    // --------------------------------------------------------
    #12;
    rst_n         = 1'b1;

    // --------------------------------------------------------
    // Test 1: ID register still works
    // --------------------------------------------------------
    cfg_rd_offset = 12'h000;
    cfg_rd_en     = 1'b1;

    #1;

    if (cfg_rd_data == 32'h5678_1234) $display("PASS: Vendor/Device ID");
    else $display("FAIL: ID = %h", cfg_rd_data);

    // --------------------------------------------------------
    // Test 2: Command/Status reset value
    // --------------------------------------------------------
    cfg_rd_offset = 12'h004;

    #1;

    if (cfg_rd_data == 32'h0000_0000) $display("PASS: Command/Status reset value");
    else $display("FAIL: Command/Status = %h", cfg_rd_data);

    // --------------------------------------------------------
    // Test 3: Config Write
    // --------------------------------------------------------
    cfg_rd_en = 1'b0;

    @(negedge clk);

    cfg_wr_en     = 1'b1;
    cfg_wr_offset = 12'h004;
    cfg_wr_data   = 32'h0000_0007;

    // Write occurs at next rising edge
    @(posedge clk);

    #1;

    cfg_wr_en     = 1'b0;

    // --------------------------------------------------------
    // Test 4: Read back
    // --------------------------------------------------------
    cfg_rd_offset = 12'h004;
    cfg_rd_en     = 1'b1;

    #1;

    if (cfg_rd_data == 32'h0000_0007) $display("PASS: Config Write/Read");
    else $display("FAIL: Config Write returned %h", cfg_rd_data);

    // --------------------------------------------------------
    // Test 5: ID must remain unchanged
    // --------------------------------------------------------
    cfg_rd_offset = 12'h000;

    #1;

    if (cfg_rd_data == 32'h5678_1234) $display("PASS: ID remains read-only");
    else $display("FAIL: ID changed to %h", cfg_rd_data);

    // --------------------------------------------------------
    // Test 6: Attempt write to Vendor/Device ID
    // --------------------------------------------------------
    cfg_rd_en = 1'b0;

    @(negedge clk);

    cfg_wr_en     = 1'b1;
    cfg_wr_offset = 12'h000;
    cfg_wr_data   = 32'hFFFF_FFFF;

    @(posedge clk);

    #1;

    cfg_wr_en     = 1'b0;

    // Read ID again
    cfg_rd_offset = 12'h000;
    cfg_rd_en     = 1'b1;

    #1;

    if (cfg_rd_data == 32'h5678_1234) $display("PASS: Vendor/Device ID is read-only");
    else $display("FAIL: Vendor/Device ID changed to %h", cfg_rd_data);

    // --------------------------------------------------------
    // Final
    // --------------------------------------------------------
    $display("");
    $display("==============================================");
    $display("       CONFIG WRITE TEST COMPLETE");
    $display("==============================================");

    $finish;

  end

endmodule
