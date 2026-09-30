interface pcie_if (
    input logic clk
);

  logic         rst_n;

  logic         rx_valid;
  logic         rx_ready;
  logic [127:0] rx_tlp;

  logic         tx_valid;
  logic         tx_ready;
  logic [127:0] tx_tlp;

endinterface
