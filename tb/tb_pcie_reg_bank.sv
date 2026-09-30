`timescale 1ns / 1ps

module tb_pcie_reg_bank;

  logic        clk;
  logic        rst_n;

  logic        wr_en;
  logic [11:0] wr_offset;
  logic [31:0] wr_data;

  logic        rd_en;
  logic [11:0] rd_offset;
  logic [31:0] rd_data;

  // ------------------------------------------------------------
  // DUT
  // ------------------------------------------------------------
  pcie_reg_bank dut (
      .clk  (clk),
      .rst_n(rst_n),

      .wr_en    (wr_en),
      .wr_offset(wr_offset),
      .wr_data  (wr_data),

      .rd_en    (rd_en),
      .rd_offset(rd_offset),
      .rd_data  (rd_data)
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

    // Initial values
    rst_n     = 1'b0;
    wr_en     = 1'b0;
    wr_offset = 12'h000;
    wr_data   = 32'h0000_0000;

    rd_en     = 1'b0;
    rd_offset = 12'h000;

    // --------------------------------------------------------
    // Reset
    // --------------------------------------------------------
    #12;
    rst_n = 1'b1;

    // --------------------------------------------------------
    // Test 1: CONTROL reset value
    // --------------------------------------------------------
    read_register(12'h000);

    if (rd_data == 32'h0000_0000) $display("PASS: CONTROL reset value");
    else $display("FAIL: CONTROL reset value = %h", rd_data);

    // --------------------------------------------------------
    // Test 2: STATUS
    // --------------------------------------------------------
    read_register(12'h004);

    if (rd_data == 32'h0000_0001) $display("PASS: STATUS read");
    else $display("FAIL: STATUS = %h", rd_data);

    // --------------------------------------------------------
    // Test 3: VERSION
    // --------------------------------------------------------
    read_register(12'h00C);

    if (rd_data == 32'h0001_0000) $display("PASS: VERSION read");
    else $display("FAIL: VERSION = %h", rd_data);

    // --------------------------------------------------------
    // Test 4: Write CONTROL
    // --------------------------------------------------------
    write_register(12'h000, 32'hA5A5_A5A5);

    read_register(12'h000);

    if (rd_data == 32'hA5A5_A5A5) $display("PASS: CONTROL write/read");
    else $display("FAIL: CONTROL = %h", rd_data);

    // --------------------------------------------------------
    // Test 5: Write DATA
    // --------------------------------------------------------
    write_register(12'h008, 32'hDEAD_BEEF);

    read_register(12'h008);

    if (rd_data == 32'hDEAD_BEEF) $display("PASS: DATA write/read");
    else $display("FAIL: DATA = %h", rd_data);

    // --------------------------------------------------------
    // Test 6: STATUS must remain read-only
    // --------------------------------------------------------
    write_register(12'h004, 32'hFFFF_FFFF);

    read_register(12'h004);

    if (rd_data == 32'h0000_0001) $display("PASS: STATUS is read-only");
    else $display("FAIL: STATUS changed to %h", rd_data);

    // --------------------------------------------------------
    // Test 7: VERSION must remain read-only
    // --------------------------------------------------------
    write_register(12'h00C, 32'hFFFF_FFFF);

    read_register(12'h00C);

    if (rd_data == 32'h0001_0000) $display("PASS: VERSION is read-only");
    else $display("FAIL: VERSION changed to %h", rd_data);

    // --------------------------------------------------------
    // Test 8: Invalid address
    // --------------------------------------------------------
    read_register(12'h010);

    if (rd_data == 32'h0000_0000) $display("PASS: Invalid register offset");
    else $display("FAIL: Invalid offset returned %h", rd_data);

    $display("");
    $display("====================================");
    $display("   REGISTER BANK TEST COMPLETE");
    $display("====================================");

    $finish;
  end

  // ------------------------------------------------------------
  // Write task
  // ------------------------------------------------------------
  task write_register(input logic [11:0] offset, input logic [31:0] value);
    begin
      @(negedge clk);

      wr_en     = 1'b1;
      wr_offset = offset;
      wr_data   = value;

      @(negedge clk);

      wr_en = 1'b0;
    end
  endtask

  // ------------------------------------------------------------
  // Read task
  // ------------------------------------------------------------
  task read_register(input logic [11:0] offset);
    begin
      rd_en     = 1'b1;
      rd_offset = offset;

      #1;

      rd_en = 1'b0;
    end
  endtask

endmodule
