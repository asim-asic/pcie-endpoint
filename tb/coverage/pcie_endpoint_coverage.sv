module pcie_endpoint_coverage (
    input logic        clk,
    input logic        rst_n,
    input logic        rx_valid,
    input logic [ 2:0] tlp_fmt,
    input logic [ 4:0] tlp_type,
    input logic        supported_tlp,
    input logic        bar0_hit,
    input logic [11:0] reg_offset,
    input logic [ 3:0] first_be,
    input logic [ 3:0] last_be,
    input logic [ 7:0] tag
);

  // ============================================================
  // TLP FORMAT DEFINITIONS
  // ============================================================

  localparam logic [2:0] FMT_3DW_NO_DATA = 3'b000;
  localparam logic [2:0] FMT_3DW_DATA = 3'b010;

  // ============================================================
  // TLP TYPE DEFINITIONS
  // ============================================================

  localparam logic [4:0] TYPE_MEM = 5'b00000;
  localparam logic [4:0] TYPE_CFG = 5'b00100;

  // ============================================================
  // TRANSACTION TYPES
  // ============================================================

  localparam logic [2:0] TRANS_MEM_RD = 3'd0;
  localparam logic [2:0] TRANS_MEM_WR = 3'd1;
  localparam logic [2:0] TRANS_CFG_RD = 3'd2;
  localparam logic [2:0] TRANS_CFG_WR = 3'd3;
  localparam logic [2:0] TRANS_UNSUP = 3'd4;

  logic [2:0] transaction;

  // ============================================================
  // TRANSACTION COVERAGE COUNTERS
  // ============================================================

  integer mem_read_count;
  integer mem_write_count;
  integer cfg_read_count;
  integer cfg_write_count;
  integer unsupported_count;

  // ============================================================
  // BAR0 COVERAGE COUNTERS
  // ============================================================

  integer bar0_hit_count;
  integer bar0_miss_count;

  // ============================================================
  // REGISTER OFFSET COVERAGE COUNTERS
  // ============================================================

  integer control_count;
  integer status_count;
  integer data_count;
  integer version_count;

  // ============================================================
  // BYTE ENABLE COVERAGE COUNTERS
  // ============================================================

  integer full_dword_be_count;
  integer partial_be_count;
  integer zero_be_count;

  // ============================================================
  // MRD TAG COVERAGE COUNTERS
  // ============================================================

  integer tag_low_count;
  integer tag_mid_count;
  integer tag_high_count;

  // ============================================================
  // TRANSACTION CLASSIFICATION
  // ============================================================

  always_comb begin

    if (!supported_tlp) begin
      transaction = TRANS_UNSUP;
    end else if ((tlp_fmt == FMT_3DW_NO_DATA) && (tlp_type == TYPE_MEM)) begin
      transaction = TRANS_MEM_RD;
    end else if ((tlp_fmt == FMT_3DW_DATA) && (tlp_type == TYPE_MEM)) begin
      transaction = TRANS_MEM_WR;
    end else if ((tlp_fmt == FMT_3DW_NO_DATA) && (tlp_type == TYPE_CFG)) begin
      transaction = TRANS_CFG_RD;
    end else if ((tlp_fmt == FMT_3DW_DATA) && (tlp_type == TYPE_CFG)) begin
      transaction = TRANS_CFG_WR;
    end else begin
      transaction = TRANS_UNSUP;
    end

  end

  // ============================================================
  // COVERAGE COUNTER UPDATE
  // ============================================================

  always_ff @(posedge clk) begin

    if (!rst_n) begin

      mem_read_count      <= 0;
      mem_write_count     <= 0;
      cfg_read_count      <= 0;
      cfg_write_count     <= 0;
      unsupported_count   <= 0;

      bar0_hit_count      <= 0;
      bar0_miss_count     <= 0;

      control_count       <= 0;
      status_count        <= 0;
      data_count          <= 0;
      version_count       <= 0;

      full_dword_be_count <= 0;
      partial_be_count    <= 0;
      zero_be_count       <= 0;

      tag_low_count       <= 0;
      tag_mid_count       <= 0;
      tag_high_count      <= 0;

    end else if (rx_valid) begin

      // ====================================================
      // TRANSACTION COVERAGE
      // ====================================================

      case (transaction)

        TRANS_MEM_RD: begin
          mem_read_count <= mem_read_count + 1;
        end

        TRANS_MEM_WR: begin
          mem_write_count <= mem_write_count + 1;
        end

        TRANS_CFG_RD: begin
          cfg_read_count <= cfg_read_count + 1;
        end

        TRANS_CFG_WR: begin
          cfg_write_count <= cfg_write_count + 1;
        end

        TRANS_UNSUP: begin
          unsupported_count <= unsupported_count + 1;
        end

        default: begin
          // No action
        end

      endcase

      // ====================================================
      // BAR0 HIT / MISS COVERAGE
      // ====================================================

      if (bar0_hit) begin
        bar0_hit_count <= bar0_hit_count + 1;
      end else begin
        bar0_miss_count <= bar0_miss_count + 1;
      end

      // ====================================================
      // REGISTER OFFSET COVERAGE
      // ====================================================

      if (bar0_hit) begin

        case (reg_offset)

          12'h000: begin
            control_count <= control_count + 1;
          end

          12'h004: begin
            status_count <= status_count + 1;
          end

          12'h008: begin
            data_count <= data_count + 1;
          end

          12'h00C: begin
            version_count <= version_count + 1;
          end

          default: begin
            // Offset outside defined register map
          end

        endcase

      end

      // ====================================================
      // BYTE ENABLE COVERAGE
      // ====================================================

      if ((first_be == 4'b1111) && (last_be == 4'b1111)) begin

        full_dword_be_count <= full_dword_be_count + 1;

      end else if ((first_be == 4'b0000) && (last_be == 4'b0000)) begin

        zero_be_count <= zero_be_count + 1;

      end else begin

        partial_be_count <= partial_be_count + 1;

      end

      // ====================================================
      // MEMORY READ TAG COVERAGE
      // ====================================================

      if (transaction == TRANS_MEM_RD) begin

        if (tag <= 8'h1F) begin

          tag_low_count <= tag_low_count + 1;

        end else if (tag <= 8'hDF) begin

          tag_mid_count <= tag_mid_count + 1;

        end else begin

          tag_high_count <= tag_high_count + 1;

        end

      end

    end

  end

  // ============================================================
  // COVERAGE REPORT
  // ============================================================

  task automatic report_coverage;

    integer covered_bins;
    integer total_bins;
    integer coverage_percent;

    begin

      covered_bins = 0;

      // 5 transaction bins
      // 2 BAR0 bins
      // 4 register offset bins
      // 3 byte enable bins
      // 3 MRd tag bins
      total_bins   = 17;

      $display("");
      $display("========================================");
      $display("       PCIe FUNCTIONAL COVERAGE");
      $display("========================================");

      // ====================================================
      // TRANSACTION COVERAGE
      // ====================================================

      if (mem_read_count > 0) begin
        $display("Memory Read     : COVERED (%0d)", mem_read_count);
        covered_bins = covered_bins + 1;
      end else begin
        $display("Memory Read     : NOT COVERED");
      end

      if (mem_write_count > 0) begin
        $display("Memory Write    : COVERED (%0d)", mem_write_count);
        covered_bins = covered_bins + 1;
      end else begin
        $display("Memory Write    : NOT COVERED");
      end

      if (cfg_read_count > 0) begin
        $display("Config Read     : COVERED (%0d)", cfg_read_count);
        covered_bins = covered_bins + 1;
      end else begin
        $display("Config Read     : NOT COVERED");
      end

      if (cfg_write_count > 0) begin
        $display("Config Write    : COVERED (%0d)", cfg_write_count);
        covered_bins = covered_bins + 1;
      end else begin
        $display("Config Write    : NOT COVERED");
      end

      if (unsupported_count > 0) begin
        $display("Unsupported TLP : COVERED (%0d)", unsupported_count);
        covered_bins = covered_bins + 1;
      end else begin
        $display("Unsupported TLP : NOT COVERED");
      end

      // ====================================================
      // BAR0 COVERAGE
      // ====================================================

      if (bar0_hit_count > 0) begin
        $display("BAR0 Hit        : COVERED (%0d)", bar0_hit_count);
        covered_bins = covered_bins + 1;
      end else begin
        $display("BAR0 Hit        : NOT COVERED");
      end

      if (bar0_miss_count > 0) begin
        $display("BAR0 Miss       : COVERED (%0d)", bar0_miss_count);
        covered_bins = covered_bins + 1;
      end else begin
        $display("BAR0 Miss       : NOT COVERED");
      end

      // ====================================================
      // REGISTER OFFSET COVERAGE
      // ====================================================

      if (control_count > 0) begin
        $display("CONTROL  0x00   : COVERED (%0d)", control_count);
        covered_bins = covered_bins + 1;
      end else begin
        $display("CONTROL  0x00   : NOT COVERED");
      end

      if (status_count > 0) begin
        $display("STATUS   0x04   : COVERED (%0d)", status_count);
        covered_bins = covered_bins + 1;
      end else begin
        $display("STATUS   0x04   : NOT COVERED");
      end

      if (data_count > 0) begin
        $display("DATA     0x08   : COVERED (%0d)", data_count);
        covered_bins = covered_bins + 1;
      end else begin
        $display("DATA     0x08   : NOT COVERED");
      end

      if (version_count > 0) begin
        $display("VERSION  0x0C   : COVERED (%0d)", version_count);
        covered_bins = covered_bins + 1;
      end else begin
        $display("VERSION  0x0C   : NOT COVERED");
      end

      // ====================================================
      // BYTE ENABLE COVERAGE
      // ====================================================

      if (full_dword_be_count > 0) begin
        $display("Full DWORD BE   : COVERED (%0d)", full_dword_be_count);
        covered_bins = covered_bins + 1;
      end else begin
        $display("Full DWORD BE   : NOT COVERED");
      end

      if (partial_be_count > 0) begin
        $display("Partial BE      : COVERED (%0d)", partial_be_count);
        covered_bins = covered_bins + 1;
      end else begin
        $display("Partial BE      : NOT COVERED");
      end

      if (zero_be_count > 0) begin
        $display("Zero/Invalid BE : COVERED (%0d)", zero_be_count);
        covered_bins = covered_bins + 1;
      end else begin
        $display("Zero/Invalid BE : NOT COVERED");
      end

      // ====================================================
      // MRD TAG COVERAGE
      // ====================================================

      if (tag_low_count > 0) begin
        $display("MRd Tag LOW     : COVERED (%0d)", tag_low_count);
        covered_bins = covered_bins + 1;
      end else begin
        $display("MRd Tag LOW     : NOT COVERED");
      end

      if (tag_mid_count > 0) begin
        $display("MRd Tag MID     : COVERED (%0d)", tag_mid_count);
        covered_bins = covered_bins + 1;
      end else begin
        $display("MRd Tag MID     : NOT COVERED");
      end

      if (tag_high_count > 0) begin
        $display("MRd Tag HIGH    : COVERED (%0d)", tag_high_count);
        covered_bins = covered_bins + 1;
      end else begin
        $display("MRd Tag HIGH    : NOT COVERED");
      end

      // ====================================================
      // FINAL COVERAGE
      // ====================================================

      coverage_percent = (covered_bins * 100) / total_bins;

      $display("----------------------------------------");

      $display("Covered Bins    : %0d / %0d", covered_bins, total_bins);

      $display("Functional Coverage : %0d%%", coverage_percent);

      $display("----------------------------------------");
      $display("");

    end

  endtask

endmodule
