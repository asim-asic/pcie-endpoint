module pcie_tlp_cfg_write (
    input logic clk,
    input logic rst_n,

    // ------------------------------------------------------------
    // Incoming TLP
    // ------------------------------------------------------------
    input logic         rx_valid,
    input logic [127:0] rx_tlp,

    // ------------------------------------------------------------
    // Configuration Space readback
    // ------------------------------------------------------------
    input  logic        cfg_rd_en,
    input  logic [11:0] cfg_rd_offset,
    output logic [31:0] cfg_rd_data,

    // ------------------------------------------------------------
    // Status
    // ------------------------------------------------------------
    output logic cfg_write_valid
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

  logic [31:0] address;
  logic [31:0] parser_data;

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

      .address(address),
      .data   (parser_data),

      .is_mem_read (is_mem_read),
      .is_mem_write(is_mem_write),
      .is_cfg_read (is_cfg_read),
      .is_cfg_write(is_cfg_write),

      .supported_tlp(supported_tlp)
  );

  // ------------------------------------------------------------
  // Configuration Space write interface
  // ------------------------------------------------------------
  logic        cfg_wr_en;
  logic [11:0] cfg_wr_offset;
  logic [31:0] cfg_wr_data;

  assign cfg_wr_en = rx_valid && is_cfg_write && supported_tlp;

  assign cfg_wr_offset = address[11:0];
  assign cfg_wr_data = parser_data;

  // ------------------------------------------------------------
  // Configuration Space
  // ------------------------------------------------------------
  pcie_config_space u_config_space (
      .clk  (clk),
      .rst_n(rst_n),

      .cfg_wr_en    (cfg_wr_en),
      .cfg_wr_offset(cfg_wr_offset),
      .cfg_wr_data  (cfg_wr_data),

      .cfg_rd_en    (cfg_rd_en),
      .cfg_rd_offset(cfg_rd_offset),
      .cfg_rd_data  (cfg_rd_data)
  );

  // ------------------------------------------------------------
  // Status
  // ------------------------------------------------------------
  assign cfg_write_valid = cfg_wr_en;

endmodule
