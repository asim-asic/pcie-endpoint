module pcie_bar_reg_integration (
    input logic clk,
    input logic rst_n,

    // Write request
    input logic        wr_en,
    input logic [31:0] wr_address,
    input logic [31:0] wr_data,

    // Read request
    input  logic        rd_en,
    input  logic [31:0] rd_address,
    output logic [31:0] rd_data,

    // Status
    output logic wr_bar0_hit,
    output logic rd_bar0_hit
);

  logic [11:0] wr_offset;
  logic [11:0] rd_offset;

  logic [31:0] reg_rd_data;

  // ------------------------------------------------------------
  // BAR0 decoder for write address
  // ------------------------------------------------------------
  pcie_bar0_decode u_wr_bar0_decode (
      .address    (wr_address),
      .bar0_hit   (wr_bar0_hit),
      .bar0_offset(wr_offset)
  );

  // ------------------------------------------------------------
  // BAR0 decoder for read address
  // ------------------------------------------------------------
  pcie_bar0_decode u_rd_bar0_decode (
      .address    (rd_address),
      .bar0_hit   (rd_bar0_hit),
      .bar0_offset(rd_offset)
  );

  // ------------------------------------------------------------
  // Register Bank
  // ------------------------------------------------------------
  pcie_reg_bank u_reg_bank (
      .clk  (clk),
      .rst_n(rst_n),

      .wr_en    (wr_en && wr_bar0_hit),
      .wr_offset(wr_offset),
      .wr_data  (wr_data),

      .rd_en    (rd_en && rd_bar0_hit),
      .rd_offset(rd_offset),
      .rd_data  (reg_rd_data)
  );

  assign rd_data = reg_rd_data;

endmodule
