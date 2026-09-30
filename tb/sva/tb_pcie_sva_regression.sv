`timescale 1ns / 1ps

module tb_pcie_sva_regression;

  logic         clk;
  logic         rst_n;
  logic         rx_valid;
  logic [127:0] rx_tlp;
  logic         tx_ready;

  logic         rx_ready;
  logic         tx_valid;
  logic [127:0] tx_tlp;

  // ============================================================
  // DUT
  // ============================================================

  pcie_endpoint_top dut (
      .clk     (clk),
      .rst_n   (rst_n),
      .rx_valid(rx_valid),
      .rx_ready(rx_ready),
      .rx_tlp  (rx_tlp),
      .tx_valid(tx_valid),
      .tx_ready(tx_ready),
      .tx_tlp  (tx_tlp)
  );

  // ============================================================
  // SVA CHECKER
  // ============================================================

  pcie_endpoint_assertions sva_checker (
      .clk          (clk),
      .rst_n        (rst_n),
      .rx_valid     (rx_valid),
      .tx_valid     (tx_valid),
      .supported_tlp(dut.supported_tlp),
      .is_mem_read  (dut.is_mem_read),
      .is_mem_write (dut.is_mem_write),
      .is_cfg_read  (dut.is_cfg_read),
      .bar0_hit     (dut.bar0_hit),
      .reg_wr_en    (dut.reg_wr_en),
      .generate_cpld(dut.generate_cpld),
      .reg_rd_data  (dut.reg_rd_data),
      .cfg_rd_data  (dut.cfg_rd_data),
      .tx_tlp       (tx_tlp)
  );

  // ============================================================
  // FUNCTIONAL COVERAGE
  // ============================================================

  pcie_endpoint_coverage coverage (
      .clk          (clk),
      .rst_n        (rst_n),
      .rx_valid     (rx_valid),
      .tlp_fmt      (dut.tlp_fmt),
      .tlp_type     (dut.tlp_type),
      .supported_tlp(dut.supported_tlp),
      .bar0_hit     (dut.bar0_hit),
      .reg_offset   (dut.bar0_offset),
      .first_be     (dut.first_be),
      .last_be      (dut.last_be),
      .tag          (dut.tag)
  );

  // ============================================================
  // COVERAGE DRIVEN STIMULUS
  // ============================================================ 

  pcie_scenario_coverage scenario_coverage (
      .clk          (clk),
      .rst_n        (rst_n),
      .rx_valid     (rx_valid),
      .supported_tlp(dut.supported_tlp),
      .is_mem_write (dut.is_mem_write),
      .is_mem_read  (dut.is_mem_read),
      .is_cfg_write (dut.is_cfg_write),
      .is_cfg_read  (dut.is_cfg_read),
      .bar0_hit     (dut.bar0_hit),
      .tx_valid     (tx_valid)
  );

  // ============================================================
  // CLOCK
  // ============================================================

  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end

  // ============================================================
  // SEND TLP TASK
  // ============================================================

  task send_tlp(input logic [127:0] tlp);
    begin

      @(negedge clk);

      rx_tlp   = tlp;
      rx_valid = 1;

      @(negedge clk);

      rx_valid = 0;
      rx_tlp   = 128'h0;

      @(posedge clk);

    end
  endtask

  // ============================================================
  // MAIN TEST
  // ============================================================

  initial begin

    rx_valid = 0;
    rx_tlp   = 128'h0;
    tx_ready = 1;
    rst_n    = 0;

    repeat (2) @(posedge clk);
    rst_n = 1;

    // ==========================================================
    // 1. MEMORY WRITE - DATA REGISTER
    // Address = BAR0 + 0x08
    // ==========================================================

    $display("\n[TEST 1] Memory Write - DATA (0x08)");

    send_tlp({32'h4000_0001, 32'h0100_050F, 32'h8000_0008, 32'hDEAD_BEEF});

    // ==========================================================
    // 2. MEMORY READ - DATA REGISTER
    // Address = BAR0 + 0x08
    // ==========================================================

    $display("[TEST 2] Memory Read - DATA (0x08)");

    send_tlp({32'h0000_0001, 32'h0100_050F, 32'h8000_0008, 32'h0000_0000});

    // ==========================================================
    // 3. CONFIG WRITE
    // Config Offset = 0x04
    // ==========================================================

    $display("[TEST 3] Config Write");

    send_tlp({32'h4400_0001, 32'h0100_050F, 32'h0000_0004, 32'h0000_0007});

    // ==========================================================
    // 4. CONFIG READ
    // Config Offset = 0x04
    // ==========================================================

    $display("[TEST 4] Config Read");

    send_tlp({32'h0400_0001, 32'h0100_050F, 32'h0000_0004, 32'h0000_0000});

    // ==========================================================
    // 5. UNSUPPORTED TLP
    // ==========================================================

    $display("[TEST 5] Unsupported TLP");

    send_tlp({32'h0500_0001, 32'h0100_050F, 32'h0000_0000, 32'h0000_0000});

    // ==========================================================
    // 6. MEMORY WRITE - CONTROL REGISTER
    // Address = BAR0 + 0x00
    // ==========================================================

    $display("[TEST 6] Memory Write - CONTROL (0x00)");

    send_tlp({32'h4000_0001, 32'h0100_050F, 32'h8000_0000, 32'h0000_0001});

    // ==========================================================
    // 7. MEMORY READ - CONTROL REGISTER
    // Address = BAR0 + 0x00
    // ==========================================================

    $display("[TEST 7] Memory Read - CONTROL (0x00)");

    send_tlp({32'h0000_0001, 32'h0100_050F, 32'h8000_0000, 32'h0000_0000});

    // ==========================================================
    // 8. MEMORY READ - STATUS REGISTER
    // Address = BAR0 + 0x04
    // ==========================================================

    $display("[TEST 8] Memory Read - STATUS (0x04)");

    send_tlp({32'h0000_0001, 32'h0100_050F, 32'h8000_0004, 32'h0000_0000});

    // ==========================================================
    // 9. MEMORY READ - VERSION REGISTER
    // Address = BAR0 + 0x0C
    // ==========================================================

    $display("[TEST 9] Memory Read - VERSION (0x0C)");

    send_tlp({32'h0000_0001, 32'h0100_050F, 32'h8000_000C, 32'h0000_0000});

    // ------------------------------------------------
    // 10. Memory Write - BAR0 MISS
    // Address = 0x8000_1000
    // Outside BAR0 range
    // ------------------------------------------------
    $display("[TEST 10] Memory Write - BAR0 MISS");

    send_tlp({32'h4000_0001, 32'h0100_050F, 32'h8000_1000, 32'hCAFE_BABE});

    // ------------------------------------------------
    // 11. Memory Read - BAR0 MISS
    // Address = 0x8000_1000
    // Outside BAR0 range
    // ------------------------------------------------
    $display("[TEST 11] Memory Read - BAR0 MISS");

    send_tlp({32'h0000_0001, 32'h0100_050F, 32'h8000_1000, 32'h0000_0000});

    // ------------------------------------------------
    // 12. Full DWORD Byte Enable
    // First BE = 1111
    // Last BE  = 1111
    // ------------------------------------------------
    $display("[TEST 12] Full DWORD Byte Enable");

    send_tlp({32'h4000_0001, 32'h0100_05FF, 32'h8000_0008, 32'h1111_1111});

    // ------------------------------------------------
    // 13. Partial Byte Enable
    // First BE = 0011
    // Last BE  = 0000
    // ------------------------------------------------
    $display("[TEST 13] Partial Byte Enable");

    send_tlp({32'h4000_0001, 32'h0100_05F3, 32'h8000_0008, 32'h2222_2222});

    // ------------------------------------------------
    // 14. Zero / Invalid Byte Enable
    // First BE = 0000
    // Last BE  = 0000
    // ------------------------------------------------
    $display("[TEST 14] Zero / Invalid Byte Enable");

    send_tlp({32'h4000_0001, 32'h0100_0500, 32'h8000_0008, 32'h3333_3333});

    // ------------------------------------------------
    // 15. MRd Tag LOW
    // Tag = 0x05
    // ------------------------------------------------
    $display("[TEST 15] MRd Tag LOW (0x05)");

    send_tlp({32'h0000_0001, 32'h0100_050F, 32'h8000_0008, 32'h0000_0000});

    // ------------------------------------------------
    // 16. MRd Tag MID
    // Tag = 0x40
    // ------------------------------------------------
    $display("[TEST 16] MRd Tag MID (0x40)");

    send_tlp({32'h0000_0001, 32'h0100_400F, 32'h8000_0008, 32'h0000_0000});

    // ------------------------------------------------
    // 17. MRd Tag HIGH
    // Tag = 0xE5
    // ------------------------------------------------
    $display("[TEST 17] MRd Tag HIGH (0xE5)");

    send_tlp({32'h0000_0001, 32'h0100_E50F, 32'h8000_0008, 32'h0000_0000});

    // ==========================================================
    // WAIT FOR FINAL TRANSACTIONS
    // ==========================================================

    repeat (3) @(posedge clk);

    // ==========================================================
    // SVA REGRESSION RESULT
    // ==========================================================

    $display("\n==============================================");
    $display("SVA POSITIVE REGRESSION COMPLETE");
    $display("Expected: All assertions PASS");
    $display("==============================================");

    // ==========================================================
    // FUNCTIONAL COVERAGE REPORT
    // ==========================================================

    coverage.report_coverage();
    scenario_coverage.report_scenario_coverage();

    $finish;

  end

endmodule
