# MIPS Processor Implementations

A comprehensive implementation of MIPS processors in Verilog, featuring both single-cycle and multi-cycle architectures with extensive instruction set support.

## 🏗️ Architecture Overview

This project implements two distinct MIPS processor architectures:

### Single-Cycle Processor
- **Execution Model**: All instructions complete in one clock cycle
- **Performance**: Higher clock period, simpler control logic
- **Implementation**: Combinational control unit with direct instruction execution

### Multi-Cycle Processor  
- **Execution Model**: Instructions execute across multiple clock cycles (3-5 cycles)
- **Performance**: Lower clock period, more complex control with state machine
- **Implementation**: Finite state machine controller with optimized resource utilization

## 📋 Instruction Set Support

### R-Type Instructions
- Arithmetic: `add`, `addu`, `sub`, `subu`
- Logical: `and`, `or`, `xor`, `nor`
- Comparison: `slt`, `sltu`
- Multiplication: `multu` (multi-cycle only)
- Move operations: `mfhi`, `mflo` (multi-cycle only)

### I-Type Instructions
- Immediate arithmetic: `addi`, `addiu`, `slti`, `sltiu`
- Immediate logical: `andi`, `ori`, `xori`
- Load upper: `lui`
- Memory operations: `lw`, `sw`
- Branch operations: `beq`, `bne`

### J-Type Instructions (Multi-cycle only)
- Jump operations: `j`, `jal`, `jr`, `jalr`

## 🔧 Key Features

- **Comprehensive ALU**: 8-operation arithmetic logic unit with overflow detection
- **Register File**: 32-register implementation with dual read ports
- **Memory System**: Separate instruction and data memory with configurable addressing
- **Control Logic**: Sophisticated control units optimized for each architecture
- **Test Infrastructure**: Complete testbenches with multiple test programs

## 📁 Project Structure

```
├── SinglecycleProcessor/
│   ├── single_cycle_mips.v      # Main single-cycle implementation
│   ├── building_blocks.v        # Memory and register file modules
│   └── *.hex                    # Test programs
├── MulticycleProcessor/
│   ├── multiCycle_final.v       # Main multi-cycle implementation
│   └── LabMultiCycleMIPS/       # Lab materials and testbenches
└── Reports/                     # Implementation documentation
```

## 🚀 Getting Started

### Prerequisites
- ModelSim or compatible Verilog simulator
- Basic understanding of MIPS assembly language

### Running Simulations

**Single-Cycle Processor:**
```bash
cd SinglecycleProcessor
# Compile and simulate with your preferred simulator
```

**Multi-Cycle Processor:**
```bash
cd MulticycleProcessor
# Load test programs and run simulation
```

## 🧪 Test Programs

The project includes several test programs:
- **basic.hex**: Fundamental instruction testing
- **isort32.hex**: Insertion sort algorithm implementation
- **advanced.hex**: Complex instruction sequences

## ⚡ Performance Characteristics

| Architecture | Clock Period | CPI | Complexity |
|--------------|--------------|-----|------------|
| Single-Cycle | High | 1.0 | Low |
| Multi-Cycle | Low | 3-5 | High |

## 🔍 Implementation Details

### Single-Cycle Design
- Combinational control logic
- Fixed datapath with multiplexers
- All functional units active simultaneously

### Multi-Cycle Design  
- State machine controller (7 states)
- Shared functional units
- Optimized resource utilization
- Support for complex operations (multiplication, jumps)

## 📊 Verification

Each implementation has been thoroughly tested with:
- Unit tests for individual components
- Integration tests with complete programs
- Timing analysis and waveform verification

---

*This project demonstrates fundamental computer architecture concepts through practical MIPS processor implementations, showcasing the trade-offs between different design approaches.*