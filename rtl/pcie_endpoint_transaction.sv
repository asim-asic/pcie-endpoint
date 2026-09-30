module pcie_endpoint_transaction (
    input logic clk,
    input logic rst_n,

    // ------------------------------------------------------------
    // RX TLP interface
    // ------------------------------------------------------------
    input logic         rx_valid,
    input logic [127:0] rx_tlp,

    // ------------------------------------------------------------
    // TX TLP interface
    // ------------------------------------------------------------
    output logic         tx_valid,
    output logic [127:0] tx_tlp
);

  // ------------------------------------------------------------
  // Memory Access outputs
  // ------------------------------------------------------------
  logic [31:0] rd_data;

  logic mem_write_valid;
  logic mem_read_valid;
  logic bar0_hit;

  // ------------------------------------------------------------
  // Parser outputs needed by CplD
  // ------------------------------------------------------------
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

  // ------------------------------------------------------------
  // Memory Access Path
  //
  // Handles:
  // MWr -> BAR0 -> Register Bank
  // MRd -> BAR0 -> Register Bank
  // ------------------------------------------------------------
  pcie_tlp_mem_access u_mem_access (
      .clk  (clk),
      .rst_n(rst_n),

      .rx_valid(rx_valid),
      .rx_tlp  (rx_tlp),

      .rd_data(rd_data),

      .mem_write_valid(mem_write_valid),
      .mem_read_valid (mem_read_valid),
      .bar0_hit       (bar0_hit)
  );

  // ------------------------------------------------------------
  // Parser
  //
  // We need Requester ID, Tag and Address for CplD generation.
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
  // Generate CplD only for a valid BAR0 Memory Read
  // ------------------------------------------------------------
  logic generate_cpld;

  assign generate_cpld = mem_read_valid && bar0_hit;

  // ------------------------------------------------------------
  // Completion with Data Generator
  // ------------------------------------------------------------
  pcie_cpld_generator u_cpld (
      .generate_cpld(generate_cpld),

      .requester_id(requester_id),
      .tag         (tag),
      .address     (address),
      .data        (rd_data),

      .tx_valid(tx_valid),
      .tx_tlp  (tx_tlp)
  );

endmodule
