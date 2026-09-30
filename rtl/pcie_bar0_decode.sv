module pcie_bar0_decode (
    input logic [31:0] address,

    output logic bar0_hit,
    output logic [11:0] bar0_offset
);

  // BAR0 configuration
  localparam logic [31:0] BAR0_BASE = 32'h8000_0000;
  localparam logic [31:0] BAR0_END = 32'h8000_0FFF;

  always_comb begin
    bar0_hit = 1'b0;
    bar0_offset = 12'h000;

    if ((address >= BAR0_BASE) && (address <= BAR0_END)) begin
      bar0_hit = 1'b1;
      bar0_offset = address - BAR0_BASE;
    end
  end
endmodule
