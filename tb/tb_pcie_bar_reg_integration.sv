`timescale 1ns / 1ps

module tb_pcie_bar_reg_integration;

  logic        clk;
  logic        rst_n;

  logic        wr_en;
  logic [31:0] wr_address;
  logic [31:0] wr_data;

  logic        rd_en;
  logic [31:0] rd_address;
  logic [31:0] rd_data;

  logic        wr_bar0_hit;
  logic        rd_bar0_hit;

  // ------------------------------------------------------------
  // DUT
  // ------------------------------------------------------------
  pcie_bar_reg_integration dut (
      .clk  (clk),
      .rst_n(rst_n),

      .wr_en     (wr_en),
      .wr_address(wr_address),
      .wr_data   (wr_data),

      .rd_en     (rd_en),
      .rd_address(rd_address),
      .rd_data   (rd_data),

      .wr_bar0_hit(wr_bar0_hit),
      .rd_bar0_hit(rd_bar0_hit)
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

    rst_n      = 1'b0;

    wr_en      = 1'b0;
    wr_address = 32'h0000_0000;
    wr_data    = 32'h0000_0000;

    rd_en      = 1'b0;
    rd_address = 32'h0000_0000;

    // --------------------------------------------------------
    // Reset
    // --------------------------------------------------------
    #12;
    rst_n = 1'b1;

    // --------------------------------------------------------
    // Test 1:
    // Write DATA register through BAR0
    //
    // BAR0 + 0x08
    // 0x80000000 + 0x08 = 0x80000008
    // --------------------------------------------------------
    write_request(32'h8000_0008, 32'hDEAD_BEEF);

    if (wr_bar0_hit) $display("PASS: Write address hits BAR0");
    else $display("FAIL: Write address did not hit BAR0");

    // --------------------------------------------------------
    // Read DATA register
    // --------------------------------------------------------
    read_request(32'h8000_0008);

    if (rd_data == 32'hDEAD_BEEF) $display("PASS: DATA read returned DEADBEEF");
    else $display("FAIL: DATA read returned %h", rd_data);

    // --------------------------------------------------------
    // Test 2:
    // Write CONTROL register
    // BAR0 + 0x00
    // --------------------------------------------------------
    write_request(32'h8000_0000, 32'hA5A5_A5A5);

    read_request(32'h8000_0000);

    if (rd_data == 32'hA5A5_A5A5) $display("PASS: CONTROL write/read through BAR0");
    else $display("FAIL: CONTROL returned %h", rd_data);

    // --------------------------------------------------------
    // Test 3:
    // Read STATUS register
    // --------------------------------------------------------
    read_request(32'h8000_0004);

    if (rd_data == 32'h0000_0001) $display("PASS: STATUS read through BAR0");
    else $display("FAIL: STATUS returned %h", rd_data);

    // --------------------------------------------------------
    // Test 4:
    // Read VERSION register
    // --------------------------------------------------------
    read_request(32'h8000_000C);

    if (rd_data == 32'h0001_0000) $display("PASS: VERSION read through BAR0");
    else $display("FAIL: VERSION returned %h", rd_data);

    // --------------------------------------------------------
    // Test 5:
    // Address outside BAR0
    // --------------------------------------------------------
    read_request(32'h9000_0000);

    if (!rd_bar0_hit) $display("PASS: Outside address rejected by BAR0");
    else $display("FAIL: Outside address incorrectly hit BAR0");

    if (rd_data == 32'h0000_0000) $display("PASS: Outside address returned zero");
    else $display("FAIL: Outside address returned %h", rd_data);

    $display("");
    $display("==============================================");
    $display("   BAR0 + REGISTER BANK INTEGRATION COMPLETE");
    $display("==============================================");

    $finish;
  end

  // ------------------------------------------------------------
  // Write task
  // ------------------------------------------------------------
  task write_request(input logic [31:0] address, input logic [31:0] data);
    begin
      @(negedge clk);

      wr_en      = 1'b1;
      wr_address = address;
      wr_data    = data;

      @(negedge clk);

      wr_en = 1'b0;
    end
  endtask

  // ------------------------------------------------------------
  // Read task
  // ------------------------------------------------------------
  task read_request(input logic [31:0] address);
    begin
      rd_address = address;
      rd_en      = 1'b1;

      #1;

      rd_en = 1'b0;
    end
  endtask

endmodule
