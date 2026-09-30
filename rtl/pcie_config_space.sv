module pcie_config_space (
    input logic clk,
    input logic rst_n,

    input logic        cfg_wr_en,
    input logic [11:0] cfg_wr_offset,
    input logic [31:0] cfg_wr_data,

    input logic        cfg_rd_en,
    input logic [11:0] cfg_rd_offset,

    output logic [31:0] cfg_rd_data
);

  // ------------------------------------------------------------
  // Identification
  // ------------------------------------------------------------
  localparam logic [15:0] VENDOR_ID = 16'h1234;
  localparam logic [15:0] DEVICE_ID = 16'h5678;

  // ------------------------------------------------------------
  // Writable configuration register
  // ------------------------------------------------------------
  logic [31:0] command_status_reg;

  // ------------------------------------------------------------
  // Configuration offsets
  // ------------------------------------------------------------
  localparam logic [11:0] ID_OFFSET = 12'h000;
  localparam logic [11:0] COMMAND_STATUS_OFFSET = 12'h004;
  localparam logic [11:0] CLASS_CODE_OFFSET = 12'h008;
  localparam logic [11:0] HEADER_OFFSET = 12'h00C;

  // ------------------------------------------------------------
  // Write logic
  // ------------------------------------------------------------
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      command_status_reg <= 32'h0000_0000;
    end else begin
      if (cfg_wr_en && (cfg_wr_offset == COMMAND_STATUS_OFFSET)) begin

        command_status_reg <= cfg_wr_data;

      end
    end
  end

  // ------------------------------------------------------------
  // Read logic
  // ------------------------------------------------------------
  always_comb begin

    cfg_rd_data = 32'h0000_0000;

    if (cfg_rd_en) begin

      case (cfg_rd_offset)

        ID_OFFSET: cfg_rd_data = {DEVICE_ID, VENDOR_ID};

        COMMAND_STATUS_OFFSET: cfg_rd_data = command_status_reg;

        CLASS_CODE_OFFSET: cfg_rd_data = 32'h0000_0000;

        HEADER_OFFSET: cfg_rd_data = 32'h0000_0000;

        default: cfg_rd_data = 32'h0000_0000;

      endcase

    end
  end

endmodule
