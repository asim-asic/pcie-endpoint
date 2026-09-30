`timescale 1ns / 1ps

module tb_pcie_tlp_parser;

  logic [127:0] tlp_data;

  logic [  2:0] tlp_fmt;
  logic [  4:0] tlp_type;
  logic [  9:0] tlp_length;

  logic [ 15:0] requester_id;
  logic [  7:0] tag;

  logic [  3:0] first_be;
  logic [  3:0] last_be;

  logic [ 31:0] address;
  logic [ 31:0] data;

  logic         is_mem_read;
  logic         is_mem_write;
  logic         is_cfg_read;
  logic         is_cfg_write;

  logic         supported_tlp;


  // ============================================================
  // DUT
  // ============================================================

  pcie_tlp_parser dut (
      .tlp_data(tlp_data),

      .tlp_fmt   (tlp_fmt),
      .tlp_type  (tlp_type),
      .tlp_length(tlp_length),

      .requester_id(requester_id),
      .tag         (tag),

      .first_be(first_be),
      .last_be (last_be),

      .address(address),
      .data   (data),

      .is_mem_read (is_mem_read),
      .is_mem_write(is_mem_write),
      .is_cfg_read (is_cfg_read),
      .is_cfg_write(is_cfg_write),

      .supported_tlp(supported_tlp)
  );


  // ============================================================
  // Test 1: Memory Write
  // ============================================================

  task test_memory_write;

    begin

      $display("");
      $display("========================================");
      $display("TEST 1: MEMORY WRITE");
      $display("========================================");

      tlp_data = {32'h40000001, 32'h0100050F, 32'h80000008, 32'hDEADBEEF};

      #10;

      $display("Fmt          = %03b", tlp_fmt);
      $display("Type         = %05b", tlp_type);
      $display("Length       = %0d", tlp_length);
      $display("Requester ID = %h", requester_id);
      $display("Tag          = %h", tag);
      $display("First BE     = %04b", first_be);
      $display("Last BE      = %04b", last_be);
      $display("Address      = %h", address);
      $display("Data         = %h", data);

      $display("Supported    = %b", supported_tlp);

      if (is_mem_write && !is_mem_read && !is_cfg_read && !is_cfg_write && supported_tlp)

        $display("RESULT: PASS");

      else $display("RESULT: FAIL");

    end

  endtask


  // ============================================================
  // Test 2: Memory Read
  // ============================================================

  task test_memory_read;

    begin

      $display("");
      $display("========================================");
      $display("TEST 2: MEMORY READ");
      $display("========================================");

      tlp_data = {32'h00000001, 32'h0100050F, 32'h80000008, 32'h00000000};

      #10;

      $display("Fmt          = %03b", tlp_fmt);
      $display("Type         = %05b", tlp_type);
      $display("Length       = %0d", tlp_length);
      $display("Requester ID = %h", requester_id);
      $display("Tag          = %h", tag);
      $display("First BE     = %04b", first_be);
      $display("Last BE      = %04b", last_be);
      $display("Address      = %h", address);

      $display("Supported    = %b", supported_tlp);

      if (is_mem_read && !is_mem_write && !is_cfg_read && !is_cfg_write && supported_tlp)

        $display("RESULT: PASS");

      else $display("RESULT: FAIL");

    end

  endtask


  // ============================================================
  // Test 3: Configuration Read Type 0
  // ============================================================

  task test_config_read;

    begin

      $display("");
      $display("========================================");
      $display("TEST 3: CONFIGURATION READ TYPE 0");
      $display("========================================");

      tlp_data = {32'h04000001, 32'h0100050F, 32'h00000000, 32'h00000000};

      #10;

      $display("Fmt          = %03b", tlp_fmt);
      $display("Type         = %05b", tlp_type);
      $display("Length       = %0d", tlp_length);
      $display("Requester ID = %h", requester_id);
      $display("Tag          = %h", tag);

      $display("Supported    = %b", supported_tlp);

      if (is_cfg_read && !is_mem_read && !is_mem_write && !is_cfg_write && supported_tlp)

        $display("RESULT: PASS");

      else $display("RESULT: FAIL");

    end

  endtask


  // ============================================================
  // Test 4: Unsupported TLP
  // ============================================================

  task test_unsupported_tlp;

    begin

      $display("");
      $display("========================================");
      $display("TEST 4: UNSUPPORTED TLP");
      $display("========================================");

      // Unsupported Type
      tlp_data = {32'h05080001, 32'h0100050F, 32'h80000008, 32'h00000000};

      #10;

      $display("Fmt          = %03b", tlp_fmt);
      $display("Type         = %05b", tlp_type);
      $display("Length       = %0d", tlp_length);

      $display("Mem Read     = %b", is_mem_read);
      $display("Mem Write    = %b", is_mem_write);
      $display("Cfg Read     = %b", is_cfg_read);
      $display("Cfg Write    = %b", is_cfg_write);

      $display("Supported    = %b", supported_tlp);

      if (!is_mem_read && !is_mem_write && !is_cfg_read && !is_cfg_write && !supported_tlp)

        $display("RESULT: PASS");

      else $display("RESULT: FAIL");

    end

  endtask


  // ============================================================
  // Main test sequence
  // ============================================================

  initial begin

    test_memory_write();

    test_memory_read();

    test_config_read();

    test_unsupported_tlp();

    $display("");
    $display("========================================");
    $display("ALL PARSER TESTS COMPLETED");
    $display("========================================");
    $display("");

    $finish;

  end

endmodule
