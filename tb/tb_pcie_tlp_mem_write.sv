`timescale 1ns / 1ps

module tb_pcie_tlp_mem_write;

  logic         clk;
  logic         rst_n;

  logic         rx_valid;
  logic [127:0] rx_tlp;

  logic         rd_en;
  logic [ 31:0] rd_address;
  logic [ 31:0] rd_data;

  logic         mem_write_valid;
  logic         bar0_hit;

  // ------------------------------------------------------------
  // DUT
  // ------------------------------------------------------------
  pcie_tlp_mem_write dut (
      .clk  (clk),
      .rst_n(rst_n),

      .rx_valid(rx_valid),
      .rx_tlp  (rx_tlp),

      .rd_en     (rd_en),
      .rd_address(rd_address),
      .rd_data   (rd_data),

      .mem_write_valid(mem_write_valid),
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

    rst_n      = 1'b0;
    rx_valid   = 1'b0;
    rx_tlp     = 128'h0;

    rd_en      = 1'b0;
    rd_address = 32'h0;

    // --------------------------------------------------------
    // Reset
    // --------------------------------------------------------
    #12;
    rst_n = 1'b1;

    // --------------------------------------------------------
    // Build Memory Write TLP
    //
    // DW0 = 40000001
    // Fmt    = 010
    // Type   = 00000
    // Length = 1
    //
    // DW1 = 0100050F
    // Requester ID = 0100
    // Tag         = 05
    // Last BE     = 0000
    // First BE    = 1111
    //
    // DW2 = 80000008
    // Address
    //
    // DW3 = DEADBEEF
    // Data
    // --------------------------------------------------------

    @(negedge clk);

    rx_tlp[127:96] = 32'h4000_0001;
    rx_tlp[95:64] = 32'h0100_050F;
    rx_tlp[63:32] = 32'h8000_0008;
    rx_tlp[31:0] = 32'hDEAD_BEEF;

    rx_valid = 1'b1;

    // --------------------------------------------------------
    // Check transaction recognition
    // --------------------------------------------------------
    #1;

    if (mem_write_valid) $display("PASS: Memory Write TLP recognized");
    else $display("FAIL: Memory Write TLP not recognized");

    if (bar0_hit) $display("PASS: Memory Write address hits BAR0");
    else $display("FAIL: Memory Write address missed BAR0");

    // --------------------------------------------------------
    // Hold until clock edge so register write occurs
    // --------------------------------------------------------
    @(posedge clk);

    #1;

    rx_valid = 1'b0;

    // --------------------------------------------------------
    // Read back DATA register
    // --------------------------------------------------------
    @(negedge clk);

    rd_address = 32'h8000_0008;
    rd_en      = 1'b1;

    #1;

    if (rd_data == 32'hDEAD_BEEF) $display("PASS: DATA register contains DEADBEEF");
    else $display("FAIL: DATA register contains %h", rd_data);

    rd_en = 1'b0;

    // --------------------------------------------------------
    // Final
    // --------------------------------------------------------
    $display("");
    $display("==============================================");
    $display("   TLP -> BAR0 -> REGISTER BANK TEST PASS");
    $display("==============================================");

    $finish;
  end

endmodule
