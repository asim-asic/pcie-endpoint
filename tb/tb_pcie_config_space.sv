`timescale 1ns / 1ps

module tb_pcie_config_space;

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
    // Test 1: Vendor ID + Device ID
    // --------------------------------------------------------
    cfg_rd_offset = 12'h000;
    cfg_rd_en     = 1'b1;

    #1;

    if (cfg_rd_data == 32'h5678_1234) $display("PASS: Vendor ID = 1234, Device ID = 5678");
    else $display("FAIL: ID register = %h", cfg_rd_data);

    // --------------------------------------------------------
    // Test 2: Command + Status
    // --------------------------------------------------------
    cfg_rd_offset = 12'h004;

    #1;

    if (cfg_rd_data == 32'h0000_0000) $display("PASS: Command/Status register");
    else $display("FAIL: Command/Status = %h", cfg_rd_data);

    // --------------------------------------------------------
    // Test 3: Class Code
    // --------------------------------------------------------
    cfg_rd_offset = 12'h008;

    #1;

    if (cfg_rd_data == 32'h0000_0000) $display("PASS: Class Code register");
    else $display("FAIL: Class Code = %h", cfg_rd_data);

    // --------------------------------------------------------
    // Test 4: Header information
    // --------------------------------------------------------
    cfg_rd_offset = 12'h00C;

    #1;

    if (cfg_rd_data == 32'h0000_0000) $display("PASS: Header information register");
    else $display("FAIL: Header information = %h", cfg_rd_data);

    // --------------------------------------------------------
    // Test 5: Unsupported offset
    // --------------------------------------------------------
    cfg_rd_offset = 12'h010;

    #1;

    if (cfg_rd_data == 32'h0000_0000) $display("PASS: Unsupported config offset");
    else $display("FAIL: Unsupported offset = %h", cfg_rd_data);

    // --------------------------------------------------------
    // Test 6: Config Write
    // --------------------------------------------------------
    cfg_rd_en     = 1'b0;

    cfg_wr_offset = 12'h004;
    cfg_wr_data   = 32'h0000_0007;
    cfg_wr_en     = 1'b1;

    @(posedge clk);
    #1;

    cfg_wr_en     = 1'b0;

    cfg_rd_offset = 12'h004;
    cfg_rd_en     = 1'b1;

    #1;

    if (cfg_rd_data == 32'h0000_0007) $display("PASS: Command/Status write/read");
    else $display("FAIL: Command/Status write/read = %h", cfg_rd_data);

    // --------------------------------------------------------
    // Disable read
    // --------------------------------------------------------
    cfg_rd_en = 1'b0;

    #1;

    if (cfg_rd_data == 32'h0000_0000) $display("PASS: Config read disabled");
    else $display("FAIL: Data remained active = %h", cfg_rd_data);

    // --------------------------------------------------------
    // Final
    // --------------------------------------------------------
    $display("");
    $display("==============================================");
    $display("       CONFIG SPACE TEST COMPLETE");
    $display("==============================================");

    $finish;

  end

endmodule
