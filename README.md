# Digital Door Lock System using Verilog HDL on ZedBoard

A Finite State Machine (FSM) based digital password security controller designed in **Verilog HDL**, verified via behavioral simulation in **Xilinx Vivado 2018.2**, and mapped to the **Digilent ZedBoard (Zynq-7000)** FPGA platform.

---

## Key Features

* **4-State Deterministic FSM:** Manages idle detection, password entry, error lockout, and door release (`LOCKED_IDLE`, `ENTER_PASS`, `WRONG_PASS`, `UNLOCKED`).
* **Presence-Triggered Authentication:** Uses a door sensor input (`SW0`) to wake the lock from idle and automatically re-lock when the user leaves.
* **Auto-Relock Safety Timer:** Counts `100,000,000` cycles on the `100 MHz` system clock to automatically relock the solenoid (`door_lock`) after **1 second**.
* **Visual Status & Blinking Feedback:** Uses a 26-bit clock divider (`blink_counter[24]`, ~1.5 Hz at 100 MHz) to blink `RED_LED` on wrong entry and `GREEN_LED` while unlocked, alongside 4 one-hot FSM state LEDs.

---

## FSM Architecture & State Encoding

| State Name | Encoding | `door_lock` | `RED_LED` | `GREEN_LED` | `status_leds` | Transition Condition |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **`LOCKED_IDLE`** | `2'b00` | `0` | `0` | `0` | `4'b0001` | Moves to `ENTER_PASS` when `door_sensor == 1` |
| **`ENTER_PASS`** | `2'b01` | `0` | `1` (Steady) | `0` | `4'b0010` | On `enter_button`: `UNLOCKED` if valid, else `WRONG_PASS` |
| **`WRONG_PASS`** | `2'b10` | `0` | Blinking | `0` | `4'b0100` | Allows re-entry; returns to `LOCKED_IDLE` if `door_sensor == 0` |
| **`UNLOCKED`** | `2'b11` | `1` | `0` | Blinking | `4'b1000` | Relocks after 1 s (`UNLOCK_TIMEOUT`) or `door_sensor == 0` |

> **Default Passcode Configuration:** `CORRECT_DIGIT1 = 2'b01` (`SW2=0, SW1=1`) and `CORRECT_DIGIT2 = 2'b10` (`SW4=1, SW3=0`).

---

## ZedBoard Hardware Pin Mapping (`constraints.xdc`)

| Signal Name | Direction | Width | ZedBoard Control | FPGA Pin | I/O Standard |
| :--- | :---: | :---: | :--- | :---: | :---: |
| `clk` | Input | 1-bit | 100 MHz Oscillator | `Y9` | `LVCMOS33` |
| `reset_n` | Input | 1-bit | `BTNC` (Active-Low Reset) | `P16` | `LVCMOS18` |
| `enter_button` | Input | 1-bit | `BTNR` (Submit Password) | `R18` | `LVCMOS18` |
| `door_sensor` | Input | 1-bit | `SW0` (Presence Sensor) | `F22` | `LVCMOS18` |
| `pass_digit1[1:0]` | Input | 2-bit | `SW2`, `SW1` (First Digit) | `H22`, `G22` | `LVCMOS18` |
| `pass_digit2[1:0]` | Input | 2-bit | `SW4`, `SW3` (Second Digit) | `H19`, `F21` | `LVCMOS18` |
| `door_lock` | Output | 1-bit | `LD0` (Lock Solenoid) | `T22` | `LVCMOS33` |
| `status_leds[3:0]` | Output | 4-bit | `LD4`, `LD3`, `LD2`, `LD1` | `W22`, `V22`, `U22`, `T21` | `LVCMOS33` |
| `RED_LED` | Output | 1-bit | `LD6` (Error / Standby) | `U19` | `LVCMOS33` |
| `GREEN_LED` | Output | 1-bit | `LD7` (Access Granted) | `U14` | `LVCMOS33` |

---

## Behavioral Simulation & Waveform Verification

![Vivado Behavioral Simulation Waveform](docs/waveform_simulation.png)

The testbench (`sim/door_lock_tb.v`) verifies all state transitions with a `10 ns` (`100 MHz`) clock period:

1. **0 ns – 50 ns (System Reset):** `reset_n = 0` holds the FSM in `LOCKED_IDLE` (`status_leds = 0001`, `door_lock = 0`).
2. **100 ns (Presence Detected):** `door_sensor` transitions high (`1`), moving the FSM to `ENTER_PASS` (`status_leds = 0010`, `RED_LED = 1`).
3. **150 ns (Invalid Passcode):** Submitting `pass_digit1 = 2'b11` and `pass_digit2 = 2'b01` moves the FSM to `WRONG_PASS` (`status_leds = 0100`, `door_lock = 0`).
4. **270 ns (Valid Passcode):** Submitting `pass_digit1 = 2'b01` and `pass_digit2 = 2'b10` transitions the FSM to `UNLOCKED` (`status_leds = 1000`, `door_lock = 1`).
5. **500 ns (Exit / Auto-Relock):** Clearing `door_sensor = 0` returns the controller to `LOCKED_IDLE` (`status_leds = 0001`, `door_lock = 0`).

---

## How to Run in Xilinx Vivado

1. Create a new RTL project in **Xilinx Vivado** targeting the **ZedBoard Zynq Evaluation and Development Kit** (`xc7z020clg484-1`).
2. Add `src/door_lock_d.v` as a **Design Source**, `constraints/constraints.xdc` as a **Constraint**, and `sim/door_lock_tb.v` as a **Simulation Source**.
3. Run **Flow → Run Simulation → Run Behavioral Simulation** (or source `sim/tb_digital_door_lock_zedboard.tcl` in the Tcl Console) to verify the 1000 ns waveform.
4. Run **Generate Bitstream** and program the ZedBoard over JTAG to test with physical switches and LEDs.
