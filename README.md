# 1 GB RAM Design (1 GiB Byte-Addressable Memory in Verilog HDL)

**Repository:** [sandeep-gowravam/1_GB_RAM_Design](https://github.com/sandeep-gowravam/1_GB_RAM_Design)

---

## 1. Overview

This repository contains the Register-Transfer Level (RTL) Verilog implementation and functional verification testbench for a **1 GiB ($1,073,741,824 \times 8$-bit) byte-addressable RAM module**. 

The architecture provides single-port synchronous read and write access driven on the rising edge of the system clock (`clk`), paired with an asynchronous active-high reset (`rst`) that initializes the output register (`dout`) to `8'd0` at `0 ns` to prevent unknown (`X`) state propagation during simulation startup.

---

## 2. Architectural Specifications

| Parameter | Specification | Mathematical Derivation / Notes |
| :--- | :--- | :--- |
| **Memory Capacity** | 1 GiB (1,073,741,824 Bytes) | $1024^3\text{ Bytes} = 2^{30}\text{ Bytes} = 8,589,934,592\text{ bits}$ |
| **Organization** | $1,073,741,824 \times 8\text{-bit}$ | Byte-addressable storage array (`reg [7:0] mem [0:(1024**3)-1]`) |
| **Address Bus Width** | 30 bits (`[29:0]`) | $\log_2(1,073,741,824) = 30\text{ bits}$ (`30'd0` to `30'd1073741823`) |
| **Data Bus Width** | 8 bits (`[7:0]`) | 1 byte per addressable memory location |
| **Read / Write Timing** | Synchronous (`posedge clk`) | 1-cycle registered read latency; single-cycle write commit |
| **Reset Mechanism** | Asynchronous (`posedge rst`) | Active-high reset clears `dout` to `8'd0` immediately |

---

## 3. Port Interface

| Signal | Direction | Width | Active Edge / Level | Functional Description |
| :--- | :--- | :--- | :--- | :--- |
| `clk` | Input | 1-bit | Rising Edge (`posedge`) | System clock synchronizing all read and write operations. |
| `rst` | Input | 1-bit | Active High (`1`) | Asynchronous reset. Clears `dout` to `8'd0` immediately when asserted. |
| `we` | Input | 1-bit | High = Write, Low = Read | Write Enable control (`1`: writes `din` to `mem[addr]`; `0`: reads `mem[addr]` to `dout`). |
| `addr` | Input | 30-bit | Level-sensitive | 30-bit address selecting one of $2^{30}$ byte locations (`0x00000000` to `0x3FFFFFFF`). |
| `din` | Input | 8-bit | Level-sensitive | Input data byte written into `mem[addr]` when `we = 1` and `rst = 0`. |
| `dout` | Output | 8-bit | Registered (`reg`) | Output data byte driven from `mem[addr]` on `posedge clk` when `we = 0` and `rst = 0`. |

---

## 4. Functional Operation & Control Truth Table

### Operational Modes
1. **Asynchronous Reset (`rst = 1`):** Asserting `rst` triggers `posedge rst` immediately without waiting for a clock edge, driving `dout <= 8'd0`. The internal memory array `mem` is intentionally left unreset to avoid multi-billion-bit reset routing overhead in hardware modeling.
2. **Write Operation (`rst = 0`, `we = 1`):** On `posedge clk`, the 8-bit value on `din` is stored into `mem[addr]`. During a write cycle, `dout` retains its previously latched value.
3. **Read Operation (`rst = 0`, `we = 0`):** On `posedge clk`, the 8-bit value stored at `mem[addr]` is sampled and driven onto `dout`.

### Control Truth Table

| `rst` | `clk` | `we` | Operating Mode | Resulting Behavior |
| :---: | :---: | :---: | :--- | :--- |
| `1` | `X` | `X` | **Asynchronous Reset** | `dout <= 8'd0` immediately; `mem` unchanged |
| `0` | Rising (`↑`) | `1` | **Synchronous Write** | `mem[addr] <= din`; `dout` holds previous state |
| `0` | Rising (`↑`) | `0` | **Synchronous Read** | `dout <= mem[addr]` |
| `0` | `0` / `1` / Falling (`↓`) | `X` | **Hold** | All states (`mem` and `dout`) remain unchanged |

---

## 5. Repository Structure

* **`memory_1gb.v`** — Synthesizable-style behavioral RTL module defining the $1024^3 \times 8$-bit memory array, synchronous read/write datapath, and asynchronous reset logic.
* **`tb_memory_1gb.v`** — Self-contained Verilog testbench verifying startup reset behavior and boundary read/write integrity at the lowest (`0`) and highest (`1,073,741,823`) addresses.
* **`README.md`** — Project documentation, interface specification, and simulation guide.

---

## 6. Verification & Timing Walkthrough

Iterating sequentially across all $1,073,741,824$ addresses in RTL simulation requires excessive runtime. Instead, `tb_memory_1gb.v` applies a **100 MHz clock** (10 ns period, rising edges at `5 ns`, `15 ns`, `25 ns`, `35 ns`, and `45 ns`) to verify reset behavior and boundary address decoding:

| Time Window | Stimulus (`rst`, `we`, `addr`, `din`) | Clock Edge Event | Expected `dout` | Verification Purpose |
| :--- | :--- | :--- | :--- | :--- |
| **0 ns – 10 ns** | `rst=1`, `we=0`, `addr=0`, `din=0` | `posedge rst` at `0 ns` | `0` | Confirms `dout` initializes cleanly to `0` without `X` states. |
| **10 ns – 20 ns** | `rst=0`, `we=1`, `addr=0`, `din=25` | `posedge clk` at `15 ns` | `0` | Writes `8'd25` to the lowest address (`0x00000000`). |
| **20 ns – 30 ns** | `rst=0`, `we=1`, `addr=1073741823`, `din=99` | `posedge clk` at `25 ns` | `0` | Writes `8'd99` to the highest address (`(1024**3) - 1`). |
| **30 ns – 40 ns** | `rst=0`, `we=0`, `addr=0` | `posedge clk` at `35 ns` | `25` | Reads back data from Address `0` and prints console output. |
| **40 ns – 50 ns** | `rst=0`, `we=0`, `addr=1073741823` | `posedge clk` at `45 ns` | `99` | Reads back data from the last address and prints console output. |

### Expected Console Output
```text
Data at Address 0    =  25 (Expected: 25)
Data at Last Address =  99 (Expected: 99)
```

---

## 7. How to Run the Simulation

### Using Icarus Verilog (`iverilog`)
1. Clone the repository:
   ```bash
   git clone [https://github.com/sandeep-gowravam/1_GB_RAM_Design.git](https://github.com/sandeep-gowravam/1_GB_RAM_Design.git)
   cd 1_GB_RAM_Design
   ```
2. Compile the RTL design and testbench:
   ```bash
   iverilog -o sim_1gb memory_1gb.v tb_memory_1gb.v
   ```
3. Run the simulation executable:
   ```bash
   vvp sim_1gb
   ```

### Using AMD/Xilinx Vivado
1. Create a new RTL project in Vivado and add `memory_1gb.v` as a **Design Source**.
2. Add `tb_memory_1gb.v` as a **Simulation Source**.
3. Run **Behavioral Simulation** (`Run Simulation -> Run Behavioral Simulation`) for `60 ns` to inspect the waveform transitions and Tcl console output.

---

## 8. Simulation & Hardware Implementation Notes

* **Host System RAM Usage:** Standard Verilog simulators represent every bit using 4-state logic (`0`, `1`, `X`, `Z`). Elaborating a $2^{30} \times 8$-bit `reg` array typically allocates approximately **2 GiB of host PC RAM** during simulation. Ensure adequate free system memory is available before launching the simulator.
* **FPGA / ASIC Synthesis Scope:** While `reg [7:0] mem [0:(1024**3)-1]` is valid for behavioral RTL modeling and functional verification, physical FPGAs contain on-chip Block RAM (BRAM) measured in megabits rather than gigabytes. In hardware deployments, multi-gigabyte storage is mapped to external **DDR3/DDR4 SDRAM** accessed through a Memory Interface Generator (MIG) or AXI4 memory controller.

---

## 9. Author

**Gowravam Sandeep Kumar**  
B.Tech in Electrical and Electronics Engineering (EEE)  
Rajiv Gandhi University of Knowledge Technologies (RGUKT), Srikakulam  
GitHub: [@sandeep-gowravam](https://github.com/sandeep-gowravam)

**Illuru Pavani Sai**  
B.Tech in  Electronics Communication Engineering (ECE)  
Rajiv Gandhi University of Knowledge Technologies (RGUKT), Srikakulam  

**Arepalli Yasaswini**  
B.Tech in Electronics Communication Engineering (ECE)  
Rajiv Gandhi University of Knowledge Technologies (RGUKT), Nuzvid 
