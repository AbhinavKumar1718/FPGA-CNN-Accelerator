# INT8 Systolic NPU — FPGA-Based CNN Accelerator

**A Verilog-based CNN accelerator using a 4×4 Weight-Stationary Systolic Array Architecture, implemented and evaluated on the PYNQ-Z2 FPGA platform.**

This project focuses on accelerating CNN convolution computations using parallel INT8 Multiply-Accumulate (MAC) operations, systolic array processing, and hardware-based ReLU activation.

---

## 1. Project Overview

The **INT8 Systolic NPU** is a compact Neural Processing Unit designed to accelerate convolution-related computations using FPGA hardware.

The accelerator uses a weight-stationary systolic array architecture, where processing elements perform parallel multiply-accumulate operations using signed 8-bit input data and weights.

The design is implemented in Verilog HDL and evaluated on the PYNQ-Z2 development board, featuring the Xilinx Zynq-7020 SoC.

### Key Features

- 4×4 Weight-Stationary Systolic Array
- Signed INT8 multiplication
- 24-bit accumulation
- Processing Element (PE)-based architecture
- Multiply-Accumulate (MAC) operations
- Input patch generation for convolution
- ReLU activation
- FSM-based computation control
- RTL simulation and functional verification
- Physical FPGA evaluation on PYNQ-Z2

---

## 2. Hardware Platform and Specifications

| Parameter | Specification |
|---|---|
| FPGA Board | PYNQ-Z2 |
| FPGA Device | Xilinx Zynq-7020 |
| Design Language | Verilog HDL |
| Data Format | Signed INT8 |
| Accumulator Width | 24-bit |
| Systolic Array | 4×4 |
| Dataflow Architecture | Weight-Stationary |
| Development Tool | Xilinx Vivado |
| Hardware Interface | AXI GPIO |

---

## 3. System Architecture

The accelerator follows a hardware-based CNN computation pipeline.

```text
       Input Feature Map
               |
               v
       Input Patch Generator
               |
               v
      4×4 Systolic Array
     +-------------------+
     | PE  | PE  | PE  | PE
     | PE  | PE  | PE  | PE
     | PE  | PE  | PE  | PE
     | PE  | PE  | PE  | PE
     +-------------------+
               |
               v
      Multiply-Accumulate
               |
               v
        ReLU Activation
               |
               v
         Output Buffer
               |
               v
        CNN Output Data
```

### Architecture Description

**1. Input Patch Generation**

The patch generator extracts the required input windows for convolution computation.

**2. Weight-Stationary Systolic Array**

The 4×4 systolic array consists of processing elements that perform parallel computations. The weight-stationary dataflow keeps weights within the processing elements while input activations propagate through the array.

**3. Multiply-Accumulate Operations**

Each processing element performs signed INT8 multiplication and accumulates intermediate results using a wider accumulator.

**4. ReLU Activation**

The ReLU unit applies the activation function:

**ReLU(x) = max(0, x)**

- If x is negative, the output is 0.
- If x is positive or zero, the output is x.

**5. Output Generation**

The resulting values are stored and made available through the output interface.

---

## 4. RTL Module Description

The RTL implementation is organized into the following modules:

| Module | Description |
|---|---|
| `cnn_layer.v` | Main CNN computation and control module |
| `patch_gen.v` | Generates input patches for convolution |
| `systolic_array_4x4.v` | Implements the 4×4 systolic array |
| `relu_unit.v` | Performs ReLU activation |
| `testbench.v` | Simulation and functional verification |

---

## 5. Convolution Computation

The accelerator performs convolution-related MAC operations.

The mathematical operation is:

**Y₍f,p₎ = max(0, Σₜ₌₀ᴷ⁻¹ X₍p₊ₜ₎ × W₍ₜ,₍f₎₎)**

Where:

- **X**: Input feature map
- **W**: Weight matrix
- **K**: Kernel size
- **f**: Filter index
- **p**: Output position
- **Y**: Output feature map

The operation multiplies input values by their corresponding weights, accumulates the products, and applies ReLU activation.

The design uses signed INT8 operands and a 24-bit accumulator to support intermediate computation results.

---

## 6. Simulation and Functional Verification

The RTL design was verified using a SystemVerilog testbench.

### Test Configuration

**Input Array:**

```text
1 2 3 4 5 6 7 8
```

**Weight Matrix:**

```text
 1   2   3   4
 5   6   7   8
 9  10  11  12
13  14  15  16
```

### Expected and Actual Output

The simulation generated the following output matrix:

```text
Filter 0:  90  118  146  174  202
Filter 1: 100  132  164  196  228
Filter 2: 110  146  182  218  254
Filter 3: 120  160  200  240  280
```

### Verification Summary

| Verification Metric | Result |
|---|---:|
| Total Output Values | 20 |
| Passed | 20 |
| Failed | 0 |
| Simulation Status | PASS |

**Result: ALL OUTPUTS MATCH**

Every generated output matched its corresponding expected value.

The simulation completed successfully with `$finish` at 1,290,000 ps.

---

## 7. FPGA Hardware Implementation

The accelerator was implemented and evaluated on the physical **PYNQ-Z2 FPGA development board**.

The FPGA was interfaced with the ARM Processing System using AXI GPIO for data loading, computation control, and output retrieval.

The hardware evaluation included:

- Loading input feature-map data.
- Loading the weight matrix.
- Starting the CNN computation.
- Monitoring computation completion.
- Reading the generated output values.

---

## 8. CPU vs FPGA Performance Evaluation

The accelerator was evaluated by comparing its measured execution latency against a Python CPU implementation.

### Performance Comparison

| Metric | CPU (Python) | FPGA |
|---|---:|---:|
| Average Latency | 895.87 µs | 113.43 µs |
| Median Latency | 888.34 µs | 110.50 µs |
| Minimum Latency | — | 102.74 µs |
| Maximum Latency | — | 180.38 µs |

### Speedup Calculation

Using average latency:

**Speedup = CPU Average Latency ÷ FPGA Average Latency**

**Speedup = 895.87 ÷ 113.43**

<text>**Speedup ≈ 7.90×**</text>

The FPGA achieved approximately **7.90× lower measured latency** than the Python CPU implementation for the computation-plus-completion-polling measurement.

### End-to-End Latency

| Measurement | Latency |
|---|---:|
| FPGA Computation + Completion Polling | 113.43 µs |
| FPGA End-to-End Execution | 24,575.61 µs |

The end-to-end measurement includes host-side communication through AXI GPIO and output retrieval.

The substantial difference between computation-plus-polling and end-to-end latency indicates that communication and data-transfer overhead are significant bottlenecks in the current implementation.

**Performance Note:**

The 113.43 µs measurement is not pure FPGA hardware computation time. It includes host-side GPIO operations and completion polling.

The CPU reference uses Python, not an optimized native C/C++ implementation. Therefore, the 7.90× result represents the measured comparison between these two implementations and is not a general-purpose CPU-versus-FPGA performance claim.

---

## 9. Repository Structure

```text
INT8-Systolic-NPU/
│
├── rtl/
│   ├── cnn_layer.v
│   ├── patch_gen.v
│   ├── relu_unit.v
│   └── systolic_array_4x4.v
│
├── testbench/
│   └── testbench.v
│
├── LICENSE
└── README.md
```

---

## 10. Tools and Technologies

- Verilog HDL
- SystemVerilog Testbench
- Xilinx Vivado
- PYNQ-Z2 FPGA
- Zynq-7000 SoC
- Systolic Array Architecture
- INT8 Arithmetic
- CNN Hardware Acceleration
- AXI GPIO

---

## 11. Project Status

| Development Stage | Status |
|---|---|
| RTL Design | Completed |
| Systolic Array Integration | Completed |
| Functional Simulation | Passed |
| Testbench Verification | Passed |
| PYNQ-Z2 Hardware Evaluation | Completed |
| Performance Measurement | Completed |
| AXI Data-Transfer Optimization | Future Work |
| FPGA Resource Utilization Analysis | Future Work |

---

## 12. Future Improvements

- Optimize AXI communication and data-transfer overhead.
- Integrate AXI DMA for more efficient data movement.
- Support larger systolic array configurations.
- Extend the accelerator to multiple CNN layers.
- Improve input and weight buffering.
- Perform FPGA resource utilization and timing analysis.
- Explore higher-throughput CNN inference architectures.

---

## 13. License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.

---

**Project Focus:** FPGA Design | VLSI | RTL Development | Digital Hardware Architecture | CNN Acceleration
