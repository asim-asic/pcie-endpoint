#!/bin/bash

set -e

echo "========================================"
echo " PCIe Endpoint v1.0 Regression"
echo "========================================"

echo
echo "[1/4] Block-Level RTL Regression"
echo "----------------------------------------"

iverilog -g2012 -o sim/parser_sim \
    rtl/pcie_tlp_parser.sv \
    tb/tb_pcie_tlp_parser.sv
vvp sim/parser_sim

iverilog -g2012 -o sim/bar0_sim \
    rtl/pcie_bar0_decode.sv \
    tb/tb_pcie_bar0_decode.sv
vvp sim/bar0_sim

iverilog -g2012 -o sim/bar_reg_sim \
    rtl/pcie_bar_reg_integration.sv \
    rtl/pcie_bar0_decode.sv \
    rtl/pcie_reg_bank.sv \
    tb/tb_pcie_bar_reg_integration.sv
vvp sim/bar_reg_sim

iverilog -g2012 -o sim/reg_bank_sim \
    rtl/pcie_reg_bank.sv \
    tb/tb_pcie_reg_bank.sv
vvp sim/reg_bank_sim

iverilog -g2012 -o sim/config_sim \
    rtl/pcie_config_space.sv \
    tb/tb_pcie_config_space.sv
vvp sim/config_sim

iverilog -g2012 -o sim/cpld_sim \
    rtl/pcie_cpld_generator.sv \
    tb/tb_pcie_cpld_generator.sv
vvp sim/cpld_sim

iverilog -g2012 -o sim/tlp_write_sim \
    rtl/pcie_tlp_mem_write.sv \
    rtl/pcie_tlp_parser.sv \
    rtl/pcie_bar_reg_integration.sv \
    rtl/pcie_bar0_decode.sv \
    rtl/pcie_reg_bank.sv \
    tb/tb_pcie_tlp_mem_write.sv
vvp sim/tlp_write_sim

iverilog -g2012 -o sim/tlp_read_sim \
    rtl/pcie_tlp_mem_access.sv \
    rtl/pcie_tlp_parser.sv \
    rtl/pcie_bar0_decode.sv \
    rtl/pcie_reg_bank.sv \
    tb/tb_pcie_tlp_mem_read.sv
vvp sim/tlp_read_sim

iverilog -g2012 -o sim/mem_access_sim \
    rtl/pcie_tlp_mem_access.sv \
    rtl/pcie_tlp_parser.sv \
    rtl/pcie_bar0_decode.sv \
    rtl/pcie_reg_bank.sv \
    tb/tb_pcie_tlp_mem_access.sv
vvp sim/mem_access_sim

iverilog -g2012 -o sim/cfg_write_sim \
    rtl/pcie_tlp_cfg_write.sv \
    rtl/pcie_tlp_parser.sv \
    rtl/pcie_config_space.sv \
    tb/tb_pcie_tlp_cfg_write.sv
vvp sim/cfg_write_sim

iverilog -g2012 -o sim/endpoint_transaction_sim \
    rtl/pcie_endpoint_transaction.sv \
    rtl/pcie_tlp_mem_access.sv \
    rtl/pcie_tlp_parser.sv \
    rtl/pcie_bar0_decode.sv \
    rtl/pcie_reg_bank.sv \
    rtl/pcie_cpld_generator.sv \
    tb/tb_pcie_endpoint_transaction.sv
vvp sim/endpoint_transaction_sim

iverilog -g2012 -o sim/endpoint_top_sim \
    rtl/pcie_endpoint_top.sv \
    rtl/pcie_tlp_parser.sv \
    rtl/pcie_bar0_decode.sv \
    rtl/pcie_reg_bank.sv \
    rtl/pcie_config_space.sv \
    rtl/pcie_cpld_generator.sv \
    tb/tb_pcie_endpoint_top.sv
vvp sim/endpoint_top_sim

echo
echo "Block-Level Regression: PASS"

echo
echo "[2/4] SVA + Coverage Regression"
echo "----------------------------------------"

vlog -sv rtl/*.sv \
    tb/coverage/pcie_endpoint_coverage.sv \
    tb/coverage/pcie_scenario_coverage.sv \
    tb/sva/pcie_endpoint_assertions.sv \
    tb/sva/tb_pcie_sva_regression.sv

vsim -c tb_pcie_sva_regression -do "run -all; quit -f"

echo
echo "SVA + Coverage Regression: PASS"

echo
echo "[3/4] SVA Negative Test"
echo "----------------------------------------"

vlog -sv rtl/*.sv \
    tb/sva/pcie_endpoint_assertions.sv \
    tb/sva/tb_pcie_sva_bug.sv

vsim -c tb_pcie_sva_bug -do "run -all; quit -f"

echo
echo "SVA Negative Test: PASS"

echo
echo "[4/4] UVM Regression"
echo "----------------------------------------"

vlog -sv rtl/*.sv tb/uvm/tb_pcie_uvm.sv

vsim -c tb_pcie_uvm -do "run -all; quit"

echo
echo "UVM Regression: PASS"

echo
echo "========================================"
echo " PCIe Endpoint v1.0 Regression PASS"
echo "========================================"

echo
exit 0
