# FPGA & VHDL Digital Logic Design (IcoBoard)

This repository contains VHDL hardware descriptions for combinational logic, sequential counters, and Finite State Machine (FSM) PWM controllers, developed and verified on a Lattice FPGA (IcoBoard & IcoExp-Board) in the Digital Technology Laboratory at RWU Ravensburg-Weingarten.

---

## 📂 Included Labs

### 1. Combinational Logic with Minterms & Maxterms (`minterm_maxterm.vhd`)
* **Description:** Implements Boolean algebra functions (Sum of Products / Product of Sums) to control RGB LED channels based on push-button and switch combinations.
* **Key Implementation Details:** Maps three push-button inputs (`BTN_S3`, `BTN_S4`, `BTN_S5`) and slide switch `S11` to discrete RGB outputs on `LED6` and `LED7`.

### 2. Function Table Logic & Color Models (`function_tables.vhd`)
* **Description:** Uses an 8-bit counter driven by a divided system clock to map numerical value ranges (`80–84`, `160–164`, `240–244`) to RGB outputs.
* **Key Implementation Details:** Demonstrates both additive (`RGB`) and subtractive (`CMY`) color mixing on dual RGB LEDs using concurrent `WITH ... SELECT` signal assignments.

### 3. Sequential Bit-Pattern Generator (`bitpattern.vhd`)
* **Description:** Generates a continuous back-and-forth two-LED traveler pattern across an 8-LED array on the IcoExp-Board.
* **Key Implementation Details:** Divides the 100 MHz system clock down to a 20 Hz step rate (50 ms period) and decodes a 13-state counter (`0..12`) into synchronized bit vectors with active-low reset control.

### 4. Three-Block FSM for PWM LED Dimming (`pwm_dimming.vhd`)
* **Description:** Controls independent RGB brightness levels via Pulse Width Modulation (PWM) despite limited hardware dip-switch inputs (`S1`, `S2`).
* **Key Implementation Details:** Structured as a clean three-block Finite State Machine (Next-State Logic, State Register, Output Logic) comparing 8-bit free-running counters against dip-switch thresholds to modulate duty cycles smoothly without flicker.

---

## 📊 Key Figures
| Design | Clock / timing | Result |
|---|---|---|
| `bitpattern.vhd` | 100 MHz ÷ 5,000,000 | 20 Hz step rate (50 ms per step), 13-state traveler pattern on 8 LEDs |
| `pwm_dimming.vhd` | 100 MHz ÷ 1,001 enable, 8-bit counter | 2 independent PWM channels (red, green), 256 brightness levels each, ≈ 390 Hz PWM frequency – above visible flicker |

---

## 🛠️ Technical Stack & Tools
* **Hardware Description Language:** VHDL (`IEEE.STD_LOGIC_1164`, `IEEE.NUMERIC_STD`)
* **Hardware:** Lattice FPGA (IcoBoard v1), IcoExp-Board, Raspberry Pi 3 Model B
* **Concepts:** Clock Division, Finite State Machines (FSM), Pulse Width Modulation (PWM), Combinational & Sequential Logic
