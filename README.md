# 6-Bit Ripple Carry Adder on FPGA (VHDL · Nexys A7)

A **6-bit ripple carry adder** built from the gate level up, using **half adders → full adders → an N-bit adder**, written in structural VHDL and running on a **Digilent Nexys A7-100T** (Artix-7) FPGA. Two 6-bit numbers are set on the switches, and the 7-bit sum is shown live in **hexadecimal** on the seven-segment display.

> **Example:** 63 + 63 = 126 → display shows **`7E`**, carry-out LED on

*ENGG 3050 Lab 1, University of Guelph*

---

## Features
- **Hierarchical, structural design:** half adder → full adder → ripple carry adder → top level
- **Parameterized width:** the adder uses a `generic N` and a `for ... generate` loop, so the same code builds an adder of any size (6-bit on the board)
- Full **7-bit result** (6-bit sum + carry-out), so 0 + 0 through 63 + 63 are all shown correctly
- **Multiplexed two-digit seven-segment display** with a hex decoder, refreshed from the 100 MHz clock
- Inputs and carry-out mirrored on the **LEDs** for easy checking

---

## Architecture

```mermaid
flowchart TB
    subgraph TOP["top_level"]
        direction LR
        SW["Switches<br/>A = SW0–SW5<br/>B = SW10–SW15"] --> RCA
        subgraph RCA["ripple_carry_adder (N = 6)"]
            direction LR
            FA0["FA 0"] -- C1 --> FA1["FA 1"] -- C2 --> FA2["FA 2"] -- C3 --> FA3["FA 3"] -- C4 --> FA4["FA 4"] -- C5 --> FA5["FA 5"]
        end
        RCA -- "Cout & Sum (7 bits)" --> MUX["Digit mux<br/>(refresh counter)"]
        MUX --> DEC["Hex → 7-segment<br/>decoder"]
        DEC --> SEG["7-Segment<br/>Display"]
        RCA -- Cout --> LED["LED 12"]
    end
```

### How it's built
| Level | Module | Implementation |
|-------|--------|----------------|
| 1 | `half_adder` | Dataflow: `SUM = A xor B`, `CARRY = A and B` |
| 2 | `full_adder` | Structural: two half adders + an OR gate for the carry |
| 3 | `ripple_carry_adder` | Structural: `N` full adders chained with `for ... generate`, so each carry-out feeds the next stage's carry-in |
| 4 | `top_level` | Connects switches → adder → LEDs and the multiplexed seven-segment display |

In a ripple carry adder each full adder has to wait for the carry from the stage before it. The carry "ripples" from bit 0 to bit 5, so the delay grows linearly with the width. That makes it the simplest and smallest adder, but not the fastest. Faster adders like carry-lookahead fix this delay.

### Files
| File | Description |
|------|-------------|
| `src/half_adder.vhd` | 1-bit half adder |
| `src/full_adder.vhd` | 1-bit full adder built from two half adders |
| `src/ripple_carry_adder.vhd` | Generic N-bit ripple carry adder |
| `src/top_level.vhd` | Board top level: I/O, display multiplexing, hex decoder |
| `tb/tb_ripple_carry_adder.vhd` | Testbench for the adder |
| `constraints/nexys_a7.xdc` | Pin and clock constraints for the Nexys A7-100T |

---

## Board Controls (Nexys A7-100T)

| Control | Function |
|---------|----------|
| `SW0`–`SW5` | Operand **A** (0–63), SW0 = LSB |
| `SW10`–`SW15` | Operand **B** (0–63), SW10 = LSB |
| `LED0`–`LED5` | Shows A |
| `LED6`–`LED11` | Shows B |
| `LED12` | Carry-out |
| 7-segment (right 2 digits) | A + B in **hexadecimal** (`00`–`7E`) |

The result updates instantly as you flip the switches, because the adder is purely combinational.

---

## Results

**Device:** Xilinx Artix-7 `xc7a100tcsg324-1` (Nexys A7-100T)  
**Tool:** Vivado 2016.3  
**Clock:** 100 MHz (used for display refresh)

### Resource Utilization (post-implementation)
| Resource | Used | Available | Utilization |
|----------|-----:|----------:|------------:|
| Slice LUTs | 13 | 63,400 | 0.02% |
| Slice Registers (FF) | 19 | 126,800 | 0.01% |
| Slices | 9 | 15,850 | 0.06% |
| Block RAM | 0 | 135 | 0% |
| DSP | 0 | 240 | 0% |
| Bonded IOB | 45 | 210 | 21.43% |

The whole design, adder plus display driver, fits in just **13 LUTs**.

### Timing (post-route)
| Metric | Value |
|--------|------:|
| Worst Negative Slack (WNS) | **+7.441 ns** |
| Worst Hold Slack (WHS) | +0.324 ns |
| Failing endpoints | 0 |

All timing constraints are met at 100 MHz. The clocked logic is the display refresh counter. The adder itself is combinational (switches → display), so it has no clock constraint.

---

## Simulation

The testbench `tb/tb_ripple_carry_adder.vhd` applies these test vectors to the 6-bit adder:

| A | B | Expected Sum | Expected Cout |
|--:|--:|-------------:|:-------------:|
| 0 | 0 | 0 | 0 |
| 1 | 1 | 2 | 0 |
| 5 | 3 | 8 | 0 |
| 10 | 20 | 30 | 0 |
| 31 | 31 | 62 | 0 |
| 63 | 63 | 62 (126 total) | **1** |

The last case checks the overflow: 63 + 63 = 126 = `1_111110`, so the sum is 62 and the carry-out is 1.

![Simulation waveform](docs/waveform.png)

---

## Repository Structure
```
ripple-carry-adder/
├── src/          # VHDL design files
├── tb/           # Testbench
├── constraints/  # Nexys A7-100T .xdc
├── scripts/      # create_project.tcl (rebuilds the Vivado project)
└── docs/         # Screenshots and reports
```

---

## How to Build

1. Clone the repo:
   ```bash
   git clone https://github.com/NUftalem/ripple-carry-adder.git
   cd ripple-carry-adder
   ```
2. Recreate the Vivado project:
   ```bash
   vivado -mode batch -source scripts/create_project.tcl
   ```
3. Open `vivado_project/ripple_carry_adder.xpr` in Vivado.
4. **Simulate:** Run Simulation → Run Behavioral Simulation
5. **Build for the board:** Run Synthesis → Run Implementation → Generate Bitstream, then program the Nexys A7 with Hardware Manager.

---

## What I Learned
- Building hardware hierarchically, from logic gates up to a multi-bit arithmetic unit
- Structural VHDL: component instantiation, port mapping, and `for ... generate` loops
- Writing reusable, parameterized modules with generics
- Driving a multiplexed seven-segment display and writing a hex decoder
- Mapping a design to real board pins with an XDC constraints file

---

## Future Improvements
- [ ] Make the testbench self-checking with `assert` statements, and test all 4,096 input combinations
- [ ] Add subtraction (two's complement) with a mode switch
- [ ] Build a carry-lookahead adder and compare its delay and LUT count with the ripple carry version
- [ ] Show the result in decimal on the display

---

## Author
**Nuftalem Daniel**  
[LinkedIn](https://www.linkedin.com/in/nuftalem-daniel-81a36a308) · [GitHub](https://github.com/NUftalem)
