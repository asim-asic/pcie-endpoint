`timescale 1ns/1ps

module tb_pcie_sva_bug;

    logic         clk;
    logic         rst_n;
    logic         rx_valid;
    logic [127:0] rx_tlp;
    logic         tx_ready;

    logic         rx_ready;
    logic         tx_valid;
    logic [127:0] tx_tlp;

    // ------------------------------------------------------------
    // DUT
    // ------------------------------------------------------------
    pcie_endpoint_top dut (
        .clk      (clk),
        .rst_n    (rst_n),
        .rx_valid (rx_valid),
        .rx_ready (rx_ready),
        .rx_tlp   (rx_tlp),
        .tx_valid (tx_valid),
        .tx_ready (tx_ready),
        .tx_tlp   (tx_tlp)
    );

    // ------------------------------------------------------------
    // DIRECT SVA CHECKER INSTANCE
    // ------------------------------------------------------------
    pcie_endpoint_assertions sva_checker (
        .clk             (clk),
        .rst_n            (rst_n),

        .rx_valid        (rx_valid),
        .tx_valid        (tx_valid),

        .supported_tlp   (dut.supported_tlp),
        .is_mem_read     (dut.is_mem_read),
        .is_mem_write    (dut.is_mem_write),
        .is_cfg_read     (dut.is_cfg_read),

        .bar0_hit        (dut.bar0_hit),
        .reg_wr_en       (dut.reg_wr_en),

        .generate_cpld   (dut.generate_cpld),

        .reg_rd_data     (dut.reg_rd_data),
        .cfg_rd_data     (dut.cfg_rd_data),

        .tx_tlp          (tx_tlp)
    );

    // ------------------------------------------------------------
    // Clock
    // ------------------------------------------------------------
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // ------------------------------------------------------------
    // Test
    // ------------------------------------------------------------
    initial begin

        rx_valid = 0;
        rx_tlp   = 128'h0;
        tx_ready = 1;

        rst_n = 0;

        repeat (2) @(posedge clk);

        rst_n = 1;

        // --------------------------------------------------------
        // Unsupported TLP
        //
        // Fmt  = 000
        // Type = 00101
        // Length = 1
        // --------------------------------------------------------
        @(negedge clk);

        rx_tlp = {
            32'h0500_0001,
            32'h0100_050F,
            32'h0000_0000,
            32'h0000_0000
        };

        rx_valid = 1;

        // --------------------------------------------------------
        // BUG INJECTION
        // Force completion generation for unsupported TLP
        // --------------------------------------------------------
        force dut.generate_cpld = 1'b1;

        @(posedge clk);

        #1;

        release dut.generate_cpld;

        rx_valid = 0;
        rx_tlp   = 128'h0;

        repeat (2) @(posedge clk);

        $display("==============================================");
        $display("SVA BUG INJECTION TEST COMPLETE");
        $display("Expected: Assertion #2 must FAIL");
        $display("==============================================");

        $finish;

    end

endmodule
