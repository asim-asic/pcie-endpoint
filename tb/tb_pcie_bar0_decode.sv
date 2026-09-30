`timescale 1ns / 1ps

module tb_pcie_bar0_decode;

  logic [31:0] address;

  logic        bar0_hit;
  logic [11:0] bar0_offset;


  // ============================================================
  // DUT
  // ============================================================

  pcie_bar0_decode dut (
      .address    (address),
      .bar0_hit   (bar0_hit),
      .bar0_offset(bar0_offset)
  );


  // ============================================================
  // Test 1: Address inside BAR0
  // ============================================================

  task test_bar0_hit;

    begin

      $display("");
      $display("========================================");
      $display("TEST 1: BAR0 HIT");
      $display("========================================");

      address = 32'h8000_0008;

      #10;

      $display("Address    = %h", address);
      $display("BAR0 Hit   = %b", bar0_hit);
      $display("BAR0 Offset= %h", bar0_offset);

      if (bar0_hit && (bar0_offset == 12'h008)) $display("RESULT: PASS");

      else $display("RESULT: FAIL");

    end

  endtask


  // ============================================================
  // Test 2: BAR0 last address
  // ============================================================

  task test_bar0_last_address;

    begin

      $display("");
      $display("========================================");
      $display("TEST 2: BAR0 LAST ADDRESS");
      $display("========================================");

      address = 32'h8000_0FFC;

      #10;

      $display("Address    = %h", address);
      $display("BAR0 Hit   = %b", bar0_hit);
      $display("BAR0 Offset= %h", bar0_offset);

      if (bar0_hit && (bar0_offset == 12'hFFC)) $display("RESULT: PASS");

      else $display("RESULT: FAIL");

    end

  endtask


  // ============================================================
  // Test 3: Address outside BAR0
  // ============================================================

  task test_bar0_miss;

    begin

      $display("");
      $display("========================================");
      $display("TEST 3: BAR0 MISS");
      $display("========================================");

      address = 32'h8000_1000;

      #10;

      $display("Address    = %h", address);
      $display("BAR0 Hit   = %b", bar0_hit);
      $display("BAR0 Offset= %h", bar0_offset);

      if (!bar0_hit && (bar0_offset == 12'h000)) $display("RESULT: PASS");

      else $display("RESULT: FAIL");

    end

  endtask


  // ============================================================
  // Main test
  // ============================================================

  initial begin

    test_bar0_hit();

    test_bar0_last_address();

    test_bar0_miss();

    $display("");
    $display("========================================");
    $display("ALL BAR0 TESTS COMPLETED");
    $display("========================================");
    $display("");

    $finish;

  end

endmodule
