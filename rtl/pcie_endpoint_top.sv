module pcie_endpoint_top (
    input logic clk,
    input logic rst_n,

    // ------------------------------------------------------------
    // RX interface
    // ------------------------------------------------------------
    input  logic         rx_valid,
    output logic         rx_ready,
    input  logic [127:0] rx_tlp,

    // ------------------------------------------------------------
    // TX interface
    // ------------------------------------------------------------
    output logic         tx_valid,
    input  logic         tx_ready,
    output logic [127:0] tx_tlp
);

  // ============================================================
  // TLP PARSER
  // ============================================================

  logic [2:0] tlp_fmt;
  logic [4:0] tlp_type;
  logic [9:0] tlp_length;

  logic [15:0] requester_id;
  logic [7:0] tag;

  logic [3:0] first_be;
  logic [3:0] last_be;

  logic [31:0] address;
  logic [31:0] parser_data;

  logic is_mem_read;
  logic is_mem_write;
  logic is_cfg_read;
  logic is_cfg_write;
  logic supported_tlp;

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

  // ============================================================
  // BAR0
  // ============================================================

  logic        bar0_hit;
  logic [11:0] bar0_offset;

  pcie_bar0_decode u_bar0 (
      .address    (address),
      .bar0_hit   (bar0_hit),
      .bar0_offset(bar0_offset)
  );

  // ============================================================
  // REGISTER BANK
  // ============================================================

  logic        reg_wr_en;
  logic [11:0] reg_wr_offset;
  logic [31:0] reg_wr_data;

  logic        reg_rd_en;
  logic [11:0] reg_rd_offset;
  logic [31:0] reg_rd_data;

  assign reg_wr_en = rx_valid && is_mem_write && supported_tlp && bar0_hit;

  assign reg_wr_offset = bar0_offset;
  assign reg_wr_data = parser_data;

  assign reg_rd_en = rx_valid && is_mem_read && supported_tlp && bar0_hit;

  assign reg_rd_offset = bar0_offset;

  pcie_reg_bank u_reg_bank (
      .clk  (clk),
      .rst_n(rst_n),

      .wr_en    (reg_wr_en),
      .wr_offset(reg_wr_offset),
      .wr_data  (reg_wr_data),

      .rd_en    (reg_rd_en),
      .rd_offset(reg_rd_offset),
      .rd_data  (reg_rd_data)
  );

  // ============================================================
  // CONFIGURATION SPACE
  // ============================================================

  logic        cfg_wr_en;
  logic [11:0] cfg_wr_offset;
  logic [31:0] cfg_wr_data;

  logic        cfg_rd_en;
  logic [11:0] cfg_rd_offset;
  logic [31:0] cfg_rd_data;

  assign cfg_wr_en = rx_valid && is_cfg_write && supported_tlp;

  assign cfg_wr_offset = address[11:0];
  assign cfg_wr_data = parser_data;

  assign cfg_rd_en = rx_valid && is_cfg_read && supported_tlp;

  assign cfg_rd_offset = address[11:0];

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

  // ============================================================
  // COMPLETION DATA SELECTION
  // ============================================================

  logic        generate_cpld;
  logic [31:0] completion_data;

  assign generate_cpld   = rx_valid && supported_tlp && ((is_mem_read && bar0_hit) || is_cfg_read);

  assign completion_data = is_cfg_read ? cfg_rd_data : reg_rd_data;

  // ============================================================
  // CplD GENERATOR
  // ============================================================

  pcie_cpld_generator u_cpld (
      .generate_cpld(generate_cpld),

      .requester_id(requester_id),
      .tag         (tag),
      .address     (address),
      .data        (completion_data),

      .tx_valid(tx_valid),
      .tx_tlp  (tx_tlp)
  );

  // ============================================================
  // SIMPLE INTERFACE HANDSHAKE
  // ============================================================

  assign rx_ready = !tx_valid || tx_ready;

endmodule
