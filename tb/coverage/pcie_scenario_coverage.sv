module pcie_scenario_coverage (
    input logic clk,
    input logic rst_n,

    input logic rx_valid,
    input logic supported_tlp,

    input logic is_mem_write,
    input logic is_mem_read,
    input logic is_cfg_write,
    input logic is_cfg_read,

    input logic bar0_hit,
    input logic tx_valid
);

  integer mwr_bar0_count;
  integer mrd_cpld_count;
  integer cfgwr_count;
  integer cfgrd_cpld_count;
  integer unsupported_count;

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      mwr_bar0_count    <= 0;
      mrd_cpld_count    <= 0;
      cfgwr_count       <= 0;
      cfgrd_cpld_count  <= 0;
      unsupported_count <= 0;
    end else if (rx_valid) begin

      // Memory Write -> BAR0 -> Register
      if (is_mem_write && supported_tlp && bar0_hit) mwr_bar0_count <= mwr_bar0_count + 1;

      // Memory Read -> BAR0 -> Completion
      if (is_mem_read && supported_tlp && bar0_hit && tx_valid)
        mrd_cpld_count <= mrd_cpld_count + 1;

      // Config Write
      if (is_cfg_write && supported_tlp) cfgwr_count <= cfgwr_count + 1;

      // Config Read -> Completion
      if (is_cfg_read && supported_tlp && tx_valid) cfgrd_cpld_count <= cfgrd_cpld_count + 1;

      // Unsupported TLP
      if (rx_valid && !supported_tlp && !tx_valid) unsupported_count <= unsupported_count + 1;
    end
  end

  task report_scenario_coverage;
    integer covered;
    begin
      covered = 0;

      $display("");
      $display("==============================================");
      $display("       PCIe SCENARIO COVERAGE");
      $display("==============================================");

      if (mwr_bar0_count > 0) begin
        $display("MWr -> BAR0 -> Register : COVERED (%0d)", mwr_bar0_count);
        covered = covered + 1;
      end else $display("MWr -> BAR0 -> Register : NOT COVERED");

      if (mrd_cpld_count > 0) begin
        $display("MRd -> BAR0 -> CplD      : COVERED (%0d)", mrd_cpld_count);
        covered = covered + 1;
      end else $display("MRd -> BAR0 -> CplD      : NOT COVERED");

      if (cfgwr_count > 0) begin
        $display("CfgWr -> Config Register : COVERED (%0d)", cfgwr_count);
        covered = covered + 1;
      end else $display("CfgWr -> Config Register : NOT COVERED");

      if (cfgrd_cpld_count > 0) begin
        $display("CfgRd -> CplD             : COVERED (%0d)", cfgrd_cpld_count);
        covered = covered + 1;
      end else $display("CfgRd -> CplD             : NOT COVERED");

      if (unsupported_count > 0) begin
        $display("Unsupported -> No CplD   : COVERED (%0d)", unsupported_count);
        covered = covered + 1;
      end else $display("Unsupported -> No CplD   : NOT COVERED");

      $display("----------------------------------------------");
      $display("Covered Scenarios : %0d / 5", covered);
      $display("Scenario Coverage : %0d%%", (covered * 100) / 5);
      $display("----------------------------------------------");
    end
  endtask

endmodule
