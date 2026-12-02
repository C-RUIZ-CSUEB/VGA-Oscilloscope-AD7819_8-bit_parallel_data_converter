# Real-Time Digital Oscilloscope (FPGA & VGA)

**Engineers:** Nahom Solomon & Christopher Ruiz-Guerra  
**Hardware:** Xilinx Artix-7 (Basys 3) | AD7819 8-Bit Parallel ADC  
**Language:** Verilog HDL  

## Project Overview
This project implements a fully functional ***Digital Oscilloscope*** on a ***Basys 3 FPGA***. The system interfaces with an external **AD7819 ADC** to sample analog signals and visualizes them in real-time on a **640×480 @ 60Hz VGA display**.

The design focuses on precise timing synchronization between the FPGA’s digital logic and the ADC’s analog-to-digital conversion process, utilizing a custom circular buffer for seamless waveform rendering.

## Technical Features
- **SAR ADC Control Logic:** Developed a custom Verilog state machine to manage the Successive Approximation Register (SAR) timing, specifically handling `CONVST`, `BUSY`, and `RD` signals.
- **Real-Time VGA Visualization:** Engineered a 25MHz pixel clock and synchronization logic (`hsync`/`vsync`) to map 8-bit digital values to vertical Y-axis pixels across a 640-pixel horizontal buffer.
- **Circular Data Buffer:** Implemented an internal memory buffer that stores 640 samples, allowing for continuous, flicker-free waveform updates at a 60Hz refresh rate.
- **Hardware Validation & Verification:** Validated six critical, interdependent timing delays using an external oscilloscope to ensure sampling occurred during the stable "data-ready" window.
- **Visual Verification:** Real-time waveform output and hardware integration results are documented in the Design Report.

### Pinout & Hardware Mapping
| Signal | Direction | Basys 3 Pin / Port | Notes |
| :--- | :--- | :--- | :--- |
| `clk` | Input | `W5` | 100 MHz onboard oscillator |
| `rst` | Input | `L2` | Active-low reset |
| `csb` | Output | `H1` | PMOD JA (ADC Chip Select) |
| `rdb` | Output | `K2` | PMOD JA (ADC Read) |
| `convstb` | Output | `H2` | PMOD JA (ADC Convert Start) |
| `busy` | Input | `G3` | ADC Busy status flag |
| `data[7:0]` | Input | PMOD JC | 8-bit parallel data (`DB0–DB7`) from AD7819 |

*(Assign `switch`, `hsync`, `vsync`, and the 12-bit VGA color channels to the standard Basys 3 onboard pins in your `.xdc` constraints file to ensure proper functionality.)*

## Repository Structure
- `/src`: Primary Verilog design file (`oscilloscope.v`), Simulation testbench (`testbench.v`) used for verification.
- `/docs`: Full technical documentation including the `FPGA_VGA_Oscilloscope_Design_Report.pdf`.

## How to Deploy
1. **Hardware:** Interface the AD7819 ADC with the Basys 3 PMOD headers as defined in the source constraints.
2. **Synthesis:** Open the project in Xilinx Vivado and add the source files from `/src`.
3. **Implementation:** Generate the bitstream and program the **Artix-7 FPGA**.
4. **Documentation:** Reference `docs/FPGA_VGA_Oscilloscope_Design_Report.pdf` for detailed hardware schematics and timing analysis.

## Images
<p align="center">
<img src="./images/20241205_144409.jpg" width="48%" alt="Oscilloscope waveform of 200kHz frequency from ADC"> <img src="./images/Simulation.png" width="48%" alt="Simulation waveform given by datasheet of ADC">
</p> 
<img src="./images/C.R_S.N_working_oscilloscope.jpg" width="48%" alt="Oscilloscope waveform of 200kHz frequency from ADC">

   
