module pcie_reg_bank (
    input logic clk,
    input logic rst_n,

    // Write interface
    input logic        wr_en,
    input logic [11:0] wr_offset,
    input logic [31:0] wr_data,

    // Read interface
    input  logic        rd_en,
    input  logic [11:0] rd_offset,
    output logic [31:0] rd_data
);

  // Register storage
  logic [31:0] control_reg;
  logic [31:0] data_reg;

  // ------------------------------------------------------------
  // Register offsets
  // ------------------------------------------------------------
  localparam logic [11:0] CONTROL_OFFSET = 12'h000;
  localparam logic [11:0] STATUS_OFFSET = 12'h004;
  localparam logic [11:0] DATA_OFFSET = 12'h008;
  localparam logic [11:0] VERSION_OFFSET = 12'h00C;

  // ------------------------------------------------------------
  // Fixed read-only registers
  // ------------------------------------------------------------
  localparam logic [31:0] STATUS_VALUE = 32'h0000_0001;
  localparam logic [31:0] VERSION_VALUE = 32'h0001_0000;

  // ------------------------------------------------------------
  // Write logic
  // ------------------------------------------------------------
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      control_reg <= 32'h0000_0000;
      data_reg    <= 32'h0000_0000;
    end else begin
      if (wr_en) begin
        case (wr_offset)

          CONTROL_OFFSET: control_reg <= wr_data;

          DATA_OFFSET: data_reg <= wr_data;

          // STATUS and VERSION are read-only
          default: ;

        endcase
      end
    end
  end

  // ------------------------------------------------------------
  // Read logic
  // ------------------------------------------------------------
  always_comb begin

    rd_data = 32'h0000_0000;

    if (rd_en) begin
      case (rd_offset)

        CONTROL_OFFSET: rd_data = control_reg;

        STATUS_OFFSET: rd_data = STATUS_VALUE;

        DATA_OFFSET: rd_data = data_reg;

        VERSION_OFFSET: rd_data = VERSION_VALUE;

        default: rd_data = 32'h0000_0000;

      endcase
    end

  end

endmodule
