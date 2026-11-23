<!---
This file is used to generate your project datasheet in TinyTapeout.
--->

## How it works

`tt_um_ctsd_modulator` is a fully differential **2nd-order Continuous-Time Sigma-Delta ($\Sigma\Delta$) Modulator (CTSD)** with an **8-tap Finite Impulse Response (FIR) feedback DAC** and a **3-tap inner feedback network**, designed in the open-source **SkyWater 130 nm (`sky130A`)** process across a 2×2 analog tile (`334.88 um x 225.76 um`).

### Architecture & Signal Chain
1. **First Active-RC Integrator (`ota1_real` + `ctsd_passives`):**
   * Differential input resistors $R_{\text{in}} = 106.4\text{ k}\Omega$ ($W = 1.41\text{ }\mu\text{m}, L = 75.0\text{ }\mu\text{m}$) feed the virtual ground nodes (`in1p`, `in1n`) of a 2-stage fully differential PMOS-LVT input OTA (`ota1_real`, 16 MOSFETs with continuous-time CMFB referenced to `ua[2] = 0.9 V`).
   * Integration capacitance $C_{\text{int1}} = 3.33\text{ pF}$ per differential branch ($40.8\text{ }\mu\text{m} \times 40.8\text{ }\mu\text{m}$ MiM) plus $2.00\text{ pF}$ Miller compensation capacitors ($25\text{ }\mu\text{m} \times 40\text{ }\mu\text{m}$ MiM).
2. **Second Active-RC Integrator (`ota2_real` + `ctsd_passives`):**
   * Inter-stage resistors $R_{12} = 47.3\text{ k}\Omega$ ($W = 1.41\text{ }\mu\text{m}, L = 33.35\text{ }\mu\text{m}$), integration capacitors $C_{\text{int2}} = 2.00\text{ pF}$ ($25\text{ }\mu\text{m} \times 40\text{ }\mu\text{m}$ MiM) and Miller compensation capacitors of $1.20\text{ pF}$ ($20\text{ }\mu\text{m} \times 30\text{ }\mu\text{m}$ MiM).
3. **1-Bit Regenerative Quantizer (`strongarm_comp`):**
   * Clocked at $f_s = 10\text{ MHz}$ (`clk`), combining a dynamic StrongArm latch (9 MOSFETs) with a cross-coupled NAND SR latch (8 MOSFETs) to drive full-swing complementary NRZ outputs on `uo_out[0]` ($Q_p$) and `uo_out[1]` ($Q_n$).
4. **7-Stage Differential Shift Register (`fir_shift_reg`) & 8-Tap FIR Resistive DAC:**
   * Seven master-slave differential flip-flops (`dff_ms`, 34 MOSFETs each) and a local clock inverter (`clk_inv`, 2 MOSFETs) delay the 1-bit bitstream in $T_s = 100\text{ ns}$ increments (`q0..q7`).
   * **Outer 8-Tap FIR DAC:** 16 high-sheet-resistance polysilicon resistors (`res_xhigh_po_0p35`, $W = 0.35\text{ }\mu\text{m}, L = 61.80\text{ }\mu\text{m} \approx 353\text{ k}\Omega$ each, parallel equivalent $44.1\text{ k}\Omega$) place spectral transmission notches at multiples of $f_s/8$ ($1.25, 2.50, 3.75, 5.00\text{ MHz}$), attenuating high-frequency quantization noise before it enters `OTA1`.
   * **Inner 3-Tap DAC ($k = 0, 1, 2$):** 6 `res_xhigh_po_0p35` resistors ($L_0 = 16.30\text{ }\mu\text{m} \approx 91.25\text{ k}\Omega$, $L_1 = 56.50\text{ }\mu\text{m} \approx 316.5\text{ k}\Omega$, $L_2 = 63.00\text{ }\mu\text{m} \approx 353.0\text{ k}\Omega$) stabilize the 2nd-order loop at `in2p`/`in2n`.
   * Together, the 22 feedback resistors synthesize **25 discrete current levels**, reducing the cycle-to-cycle RMS voltage step at the output of `OTA1` by **$3.35\times$** (from $442.99\text{ mV}$ in 1-Tap NRZ down to $132.08\text{ mV}$ in Post-Layout PEX), eliminating OTA slewing compression and achieving **$\text{SNDR} = 56.80\text{ dB}$ ($\text{ENOB} = 9.14\text{ bits}$)** and **$\text{DR} = 68.5\text{ dB}$** at $\text{OSR} = 256$ ($f_B = 19.53\text{ kHz}$).

## How to test

1. **Power and Reference Setup:**
   * Apply $V_{\text{PWR}} = 1.8\text{ V}$ and $V_{\text{GND}} = 0.0\text{ V}$.
   * Bias the common-mode reference pin `ua[2]` at $V_{\text{CM}} = 0.90\text{ V}$ (low-impedance source decoupled with a $100\text{ nF}$ ceramic capacitor to ground).
2. **Clock and Differential Input:**
   * Drive `clk` with a clean $10\text{ MHz}$ CMOS square wave ($0\text{ V}$ to $1.8\text{ V}$, $50\%$ duty cycle).
   * Apply a differential audio/baseband signal ($f_{\text{in}} \le 19.53\text{ kHz}$) centered around $0.90\text{ V}$ to `ua[0]` ($V_{ip} = 0.9\text{ V} + V_{\text{amp}}\sin(2\pi f_{\text{in}} t)$) and `ua[1]` ($V_{in} = 0.9\text{ V} - V_{\text{amp}}\sin(2\pi f_{\text{in}} t)$), with nominal amplitude $V_{\text{amp}} = 0.65\text{ V}$ ($1.30\text{ V}_{\text{pp,diff}}$).
3. **Output Capture and Decimation:**
   * Capture the 1-bit complementary bitstream at `uo_out[0]` ($Q_p$) and `uo_out[1]` ($Q_n$) synchronously with `clk` using a logic analyzer or FPGA, and apply a digital $\text{sinc}^3$ or low-pass decimation filter at $\text{OSR} = 256$ ($f_B = 19.53\text{ kHz}$).

## External hardware

* External $0.90\text{ V}$ reference source for `ua[2]` ($V_{\text{CM}}$).
* Differential analog signal source or single-ended-to-differential driver centered at $0.90\text{ V}$ driving `ua[0]` and `ua[1]`.
* $10\text{ MHz}$ low-jitter CMOS clock source on `clk` and FPGA / logic analyzer to capture and decimate `uo_out[0]` / `uo_out[1]`.
