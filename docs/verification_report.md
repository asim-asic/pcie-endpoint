# PCIe Endpoint v1.0 — Verification Report

## 1. Verification Overview

## 2. Block-Level RTL Regression
- Parser
- BAR0
- Register Bank
- Config Space
- CplD Generator
- Memory Write
- Memory Read
- Memory Access
- Config Write
- Endpoint Transaction
- Endpoint Top

## 3. SVA Verification
- 5 assertions
- Positive regression
- Negative assertion test

## 4. Functional Coverage
- 17/17 bins
- 100%

## 5. Scenario Coverage
- 5/5 scenarios
- 100%

## 6. UVM Verification
- MWr
- MRd + CplD
- CfgWr
- CfgRd + CplD
- Unsupported TLP

## 7. Final Regression Result

| Verification Layer | Result |
|---|---|
| Block-Level RTL | PASS |
| SVA | PASS |
| Functional Coverage | 100% |
| Scenario Coverage | 100% |
| Negative SVA | PASS |
| UVM | PASS |
| Overall | PASS |
