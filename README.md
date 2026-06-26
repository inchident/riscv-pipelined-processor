# 32-bit RISC-V Pipelined Processor

This repository contains the Verilog implementation of a 32-bit, 5-stage pipelined RISC-V processor. The design implements core instructions of the RV32I base integer instruction set and focuses on efficient pipeline execution through robust hazard management and data forwarding.

## Architecture Overview
The processor is divided into the classic 5-stage pipeline:
1. **Instruction Fetch (IF):** Fetches the next instruction and updates the PC.
2. **Instruction Decode (ID):** Decodes instructions, reads registers, and resolves branches early to minimize control hazard penalties.
3. **Execute (EX):** Performs arithmetic/logical operations and calculates memory addresses.
4. **Memory (MEM):** Handles data memory reads/writes.
5. **Writeback (WB):** Writes results back to the register file.

The top-level module (`risc.v`) connects these stages using synchronous pipeline registers (`IF_ID`, `ID_EX`, `EX_MEM`, `MEM_WB`).

## Key Features & Hazard Management
To maintain high throughput (IPC close to 1), this processor includes dedicated hardware to resolve pipeline hazards:

* **Data Hazards & Forwarding:** * Implements Data Forwarding (Bypassing) to resolve Read-After-Write (RAW) dependencies without stalling. 
  * Forwarding Units bypass ALU results directly to the Execute stage (`FUex`) and the Branch resolution stage (`FUbranch`).
* **Load-Use Hazards:** * A dedicated Hazard Detection Unit monitors for Load-Use dependencies. 
  * If a dependency is detected, it stalls the Program Counter and `IF_ID` register, while flushing the `ID_EX` register with a bubble.
* **Control Hazards:** * Branches are evaluated early in the Decode (ID) stage.
  * If a branch is taken, the `IF_ID` register is flushed by inserting a standard RISC-V NOP instruction (`32'h00000013`).

## Future Improvements
* [ ] **Critical Path Optimization (Load-Branch Hazard):** Replace the aggressive MEM-to-ID forwarding path for `lw` $\rightarrow$ independent instruction $\rightarrow$ `branch` sequences. To prevent severe timing violations in the branch comparator, I plan to introduce a hardware stall (NOP insertion) for this specific edge case to prioritize a higher clock frequency over a marginal IPC gain.
* [ ] **Instruction Memory:** Implement a ROM module for easier assembly program loading and testing.
* [ ] **Branch Prediction:** Add a 1-bit or 2-bit dynamic branch prediction scheme to further reduce control hazard penalties.
* [ ] **ISA Expansion:** Extend support to include the M-extension (Hardware Multiply/Divide).