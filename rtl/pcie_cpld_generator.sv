module pcie_cpld_generator (
    input logic generate_cpld,

    input logic [15:0] requester_id,
    input logic [ 7:0] tag,
    input logic [31:0] address,
    input logic [31:0] data,

    output logic         tx_valid,
    output logic [127:0] tx_tlp
);

  logic [31:0] cpld_dw0;
  logic [31:0] cpld_dw1;
  logic [31:0] cpld_dw2;
  logic [31:0] cpld_dw3;

  assign cpld_dw0 = 32'h4A00_0001;
  assign cpld_dw1 = 32'h0200_0004;

  assign cpld_dw2 = {requester_id, tag, 1'b0, address[6:0]};

  assign cpld_dw3 = data;

  assign tx_valid = generate_cpld;

  assign tx_tlp   = generate_cpld ? {cpld_dw0, cpld_dw1, cpld_dw2, cpld_dw3} : 128'h0;

endmodule
