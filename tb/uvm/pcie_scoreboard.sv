`ifndef PCIE_SCOREBOARD_SV
`define PCIE_SCOREBOARD_SV

`include "uvm_macros.svh"

import uvm_pkg::*;

`include "pcie_transaction.sv"

class pcie_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(pcie_scoreboard)

    uvm_analysis_imp #(pcie_transaction, pcie_scoreboard) analysis_export;

    // Memory transaction tracking
    bit [31:0] expected_data;
    bit [31:0] expected_address;
    bit        mem_write_seen;

    // Configuration transaction tracking
    bit [31:0] expected_cfg_data;
    bit        cfg_read_seen;

    bit unsupported_seen;

    function new(string name = "pcie_scoreboard",
                 uvm_component parent = null);

        super.new(name, parent);

        analysis_export = new("analysis_export", this);

        expected_data    = 32'h0000_0000;
        expected_address = 32'h0000_0000;
        mem_write_seen   = 1'b0;

        expected_cfg_data = 32'h0000_0000;
        cfg_read_seen     = 1'b0;
        unsupported_seen = 0;
    endfunction


    virtual function void write(pcie_transaction tr);

        // ========================================================
        // RX Memory Write
        // ========================================================

        if (!tr.is_tx &&
            tr.tlp_type == 5'b00000 &&
            tr.tlp_fmt  == 3'b010) begin

            expected_address = tr.address;
            expected_data    = tr.data;
            mem_write_seen   = 1'b1;

            `uvm_info(
                "SCOREBOARD",
                $sformatf(
                    "MWr observed: Addr=0x%08h Data=0x%08h",
                    tr.address,
                    tr.data
                ),
                UVM_MEDIUM
            );

        end


        // ========================================================
        // RX Memory Read
        // ========================================================

        else if (!tr.is_tx &&
                 tr.tlp_type == 5'b00000 &&
                 tr.tlp_fmt  == 3'b000) begin

            // This is a Memory Read, not a Config Read
            cfg_read_seen = 1'b0;

            `uvm_info(
                "SCOREBOARD",
                $sformatf(
                    "MRd observed: Addr=0x%08h Tag=0x%02h",
                    tr.address,
                    tr.tag
                ),
                UVM_MEDIUM
            );

        end


        // ========================================================
        // TX Completion with Data
        // ========================================================

        else if (tr.is_tx &&
                 tr.tlp_type == 5'b01010) begin
            
            if (unsupported_seen) begin

   		 `uvm_error("SCOREBOARD",
        		"FAIL: Unsupported TLP generated an unexpected CplD")

    		unsupported_seen = 0;
	    end
		 
            // ----------------------------------------------------
            // CplD for Memory Read
            // ----------------------------------------------------

            if (mem_write_seen) begin

                if (tr.data == expected_data) begin

                    `uvm_info(
                        "SCOREBOARD",
                        $sformatf(
                            "MRd CplD PASS: Expected=0x%08h Actual=0x%08h",
                            expected_data,
                            tr.data
                        ),
                        UVM_MEDIUM
                    );

                end
                else begin

                    `uvm_error(
                        "SCOREBOARD",
                        $sformatf(
                            "MRd CplD FAIL: Expected=0x%08h Actual=0x%08h",
                            expected_data,
                            tr.data
                        )
                    );

                end

                // Memory Read transaction is now complete
                mem_write_seen = 1'b0;

            end

            // ----------------------------------------------------
            // CplD for Config Read
            // ----------------------------------------------------

            else if (cfg_read_seen) begin

                if (tr.data == expected_cfg_data) begin

                    `uvm_info(
                        "SCOREBOARD",
                        $sformatf(
                            "CfgRd CplD PASS: Expected=0x%08h Actual=0x%08h",
                            expected_cfg_data,
                            tr.data
                        ),
                        UVM_MEDIUM
                    );

                end
                else begin

                    `uvm_error(
                        "SCOREBOARD",
                        $sformatf(
                            "CfgRd CplD FAIL: Expected=0x%08h Actual=0x%08h",
                            expected_cfg_data,
                            tr.data
                        )
                    );

                end

                // Config Read transaction is now complete
                cfg_read_seen = 1'b0;

            end

            // ----------------------------------------------------
            // Unknown Completion
            // ----------------------------------------------------

            else begin

                `uvm_error(
                    "SCOREBOARD",
                    "CplD received without a known MRd or CfgRd"
                );

            end

        end


        // ========================================================
        // RX Config Write
        // ========================================================

        else if (!tr.is_tx &&
                 tr.tlp_type == 5'b00100 &&
                 tr.tlp_fmt  == 3'b010) begin

            expected_cfg_data = tr.data;

            `uvm_info(
                "SCOREBOARD",
                $sformatf(
                    "CfgWr observed: Offset=0x%08h Data=0x%08h",
                    tr.address,
                    tr.data
                ),
                UVM_MEDIUM
            );

        end


        // ========================================================
        // RX Config Read
        // ========================================================

        else if (!tr.is_tx &&
                 tr.tlp_type == 5'b00100 &&
                 tr.tlp_fmt  == 3'b000) begin

            cfg_read_seen = 1'b1;

            `uvm_info(
                "SCOREBOARD",
                $sformatf(
                    "CfgRd observed: Offset=0x%08h",
                    tr.address
                ),
                UVM_MEDIUM
            );

        end

	else if (!tr.is_tx &&
         tr.tlp_type == 5'b00101 &&
         tr.tlp_fmt  == 3'b000) begin

         unsupported_seen = 1;

        `uvm_info("SCOREBOARD", "Unsupported TLP observed: expecting NO CplD", UVM_MEDIUM);
        end

    endfunction

endclass

`endif
