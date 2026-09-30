module pcie_tlp_mem_write (
    input logic clk,
    input logic rst_n,

    // Incoming TLP
    input logic         rx_valid,
    input logic [127:0] rx_tlp,

    // Register readback
    input  logic        rd_en,
    input  logic [31:0] rd_address,
    output logic [31:0] rd_data,

    // Status
    output logic mem_write_valid,
    output logic bar0_hit
);

  // ------------------------------------------------------------
  // TLP Parser outputs
  // ------------------------------------------------------------
  logic [ 2:0] tlp_fmt;
  logic [ 4:0] tlp_type;
  logic [ 9:0] tlp_length;

  logic [15:0] requester_id;
  logic [ 7:0] tag;

  logic [ 3:0] first_be;
  logic [ 3:0] last_be;

  logic [31:0] tlp_address;
  logic [31:0] tlp_data;

  logic        is_mem_read;
  logic        is_mem_write;
  logic        is_cfg_read;
  logic        is_cfg_write;
  logic        supported_tlp;

  // ------------------------------------------------------------
  // TLP Parser
  // ------------------------------------------------------------
  pcie_tlp_parser u_parser (
      .tlp_data(rx_tlp),

      .tlp_fmt   (tlp_fmt),
      .tlp_type  (tlp_type),
      .tlp_length(tlp_length),

      .requester_id(requester_id),
      .tag         (tag),

      .first_be(first_be),
      .last_be (last_be),

      .address(tlp_address),
      .data   (tlp_data),

      .is_mem_read (is_mem_read),
      .is_mem_write(is_mem_write),
      .is_cfg_read (is_cfg_read),
      .is_cfg_write(is_cfg_write),

      .supported_tlp(supported_tlp)
  );

  // ------------------------------------------------------------
  // BAR0 + Register Bank interface
  // ------------------------------------------------------------
  logic wr_bar0_hit;
  logic rd_bar0_hit;

  logic reg_wr_en;

  // A valid Memory Write TLP becomes a register write request.
  assign reg_wr_en = rx_valid && is_mem_write && supported_tlp;

  // ------------------------------------------------------------
  // BAR0 + Register Bank
  // ------------------------------------------------------------
  pcie_bar_reg_integration u_bar_reg (
      .clk  (clk),
      .rst_n(rst_n),

      .wr_en     (reg_wr_en),
      .wr_address(tlp_address),
      .wr_data   (tlp_data),

      .rd_en     (rd_en),
      .rd_address(rd_address),
      .rd_data   (rd_data),

      .wr_bar0_hit(wr_bar0_hit),
      .rd_bar0_hit(rd_bar0_hit)
  );

  // ------------------------------------------------------------
  // Status outputs
  // ------------------------------------------------------------
  assign mem_write_valid = rx_valid && is_mem_write && supported_tlp;

  assign bar0_hit = wr_bar0_hit;

endmodule
