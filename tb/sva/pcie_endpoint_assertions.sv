module pcie_endpoint_assertions (
    input logic         clk,
    input logic         rst_n,

    input logic         rx_valid,
    input logic         tx_valid,

    input logic         supported_tlp,
    input logic         is_mem_read,
    input logic         is_mem_write,
    input logic         is_cfg_read,

    input logic         bar0_hit,
    input logic         reg_wr_en,

    input logic         generate_cpld,

    input logic [31:0]  reg_rd_data,
    input logic [31:0]  cfg_rd_data,

    input logic [127:0] tx_tlp
);

    // ------------------------------------------------------------
    // 1. Register write enable must only occur for a valid
    //    supported Memory Write targeting BAR0.
    // ------------------------------------------------------------
    property p_valid_mem_write_enable;
        @(posedge clk) disable iff (!rst_n)
        reg_wr_en |-> (
            rx_valid &&
            is_mem_write &&
            supported_tlp &&
            bar0_hit
        );
    endproperty

    a_valid_mem_write_enable:
        assert property (p_valid_mem_write_enable)
        else $error("SVA FAIL: Invalid register write enable");


    // ------------------------------------------------------------
    // 2. Unsupported TLP must never generate a completion.
    // ------------------------------------------------------------
    property p_unsupported_no_completion;
        @(posedge clk) disable iff (!rst_n)
        (rx_valid && !supported_tlp) |-> !generate_cpld;
    endproperty

    a_unsupported_no_completion:
        assert property (p_unsupported_no_completion)
        else $error("SVA FAIL: Unsupported TLP generated CplD");


    // ------------------------------------------------------------
    // 3. Whenever the endpoint generates a completion,
    //    TX valid must be asserted.
    // ------------------------------------------------------------
    property p_completion_has_tx_valid;
        @(posedge clk) disable iff (!rst_n)
        generate_cpld |-> tx_valid;
    endproperty

    a_completion_has_tx_valid:
        assert property (p_completion_has_tx_valid)
        else $error("SVA FAIL: CplD generated without TX valid");


    // ------------------------------------------------------------
    // 4. Memory Read completion must return the register data.
    // ------------------------------------------------------------
    property p_mem_read_completion_data;
        @(posedge clk) disable iff (!rst_n)
        (tx_valid && is_mem_read) |-> (tx_tlp[31:0] == reg_rd_data);
    endproperty

    a_mem_read_completion_data:
        assert property (p_mem_read_completion_data)
        else $error("SVA FAIL: Memory Read CplD data mismatch");


    // ------------------------------------------------------------
    // 5. Config Read completion must return config-space data.
    // ------------------------------------------------------------
    property p_cfg_read_completion_data;
        @(posedge clk) disable iff (!rst_n)
        (tx_valid && is_cfg_read) |-> (tx_tlp[31:0] == cfg_rd_data);
    endproperty

    a_cfg_read_completion_data:
        assert property (p_cfg_read_completion_data)
        else $error("SVA FAIL: Config Read CplD data mismatch");

endmodule

/*
bind pcie_endpoint_top pcie_endpoint_assertions sva_checker (
    .clk             (clk),
    .rst_n           (rst_n),

    .rx_valid        (rx_valid),
    .tx_valid        (tx_valid),

    .supported_tlp   (supported_tlp),
    .is_mem_read     (is_mem_read),
    .is_mem_write    (is_mem_write),
    .is_cfg_read     (is_cfg_read),

    .bar0_hit        (bar0_hit),
    .reg_wr_en       (reg_wr_en),

    .generate_cpld   (generate_cpld),

    .reg_rd_data     (reg_rd_data),
    .cfg_rd_data     (cfg_rd_data),

    .tx_tlp          (tx_tlp)
);
*/
