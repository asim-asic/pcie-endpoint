module pcie_tlp_mem_access (
    input logic clk,
    input logic rst_n,

    // Incoming TLP
    input logic         rx_valid,
    input logic [127:0] rx_tlp,

    // Read response from register space
    output logic [31:0] rd_data,

    // Transaction status
    output logic mem_write_valid,
    output logic mem_read_valid,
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
  // BAR0 hit detection
  // ------------------------------------------------------------
  logic        bar0_decode_hit;
  logic [11:0] bar0_offset;

  pcie_bar0_decode u_bar0 (
      .address    (tlp_address),
      .bar0_hit   (bar0_decode_hit),
      .bar0_offset(bar0_offset)
  );

  // ------------------------------------------------------------
  // Register Bank
  // ------------------------------------------------------------
  logic [31:0] reg_rd_data;

  logic        reg_wr_en;
  logic        reg_rd_en;

  assign reg_wr_en = rx_valid && is_mem_write && supported_tlp && bar0_decode_hit;

  assign reg_rd_en = rx_valid && is_mem_read && supported_tlp && bar0_decode_hit;

  pcie_reg_bank u_reg_bank (
      .clk  (clk),
      .rst_n(rst_n),

      .wr_en    (reg_wr_en),
      .wr_offset(bar0_offset),
      .wr_data  (tlp_data),

      .rd_en    (reg_rd_en),
      .rd_offset(bar0_offset),
      .rd_data  (reg_rd_data)
  );

  // ------------------------------------------------------------
  // Outputs
  // ------------------------------------------------------------
  assign rd_data = reg_rd_data;

  assign mem_write_valid = rx_valid && is_mem_write && supported_tlp;

  assign mem_read_valid = rx_valid && is_mem_read && supported_tlp;

  assign bar0_hit = bar0_decode_hit;

endmodule
