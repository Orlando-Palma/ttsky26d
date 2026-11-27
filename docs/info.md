<!---
This file is used to generate your project datasheet in TinyTapeout.
--->

## How it works

`tt_um_ctsd_modulator` is a fully differential **2nd-order continuous-time sigma-delta (CT ΣΔ) modulator** in SkyWater 130 nm (`sky130A`), on a 2×2 analog tile. It runs at $f_s = 10$ MHz with OSR = 256, which gives a signal band $f_B = 19.53$ kHz. The 1-bit output stream comes out on `uo_out[0]` / `uo_out[1]`.

### Loop

* **Integrator 1 (active-RC):** $R_{in} = 150$ kΩ per side into the virtual ground of OTA1, $C_1 = 3.33$ pF per side (2 MIM caps).
* **Integrator 2 (active-RC):** $R_{12} = 133.3$ kΩ, $C_2 = 1.0$ pF per side.
* **OTAs (×2):** two-stage Miller amplifiers with a PMOS-LVT input pair, a resistive common-mode self-bias in stage 1 and an output CMFB referenced to `ua[2]`.
  * Simulated at tt/27 °C/1.8 V: A0 66 dB, GBW 12 MHz, PM 70°.
  * Post-layout extraction: GBW 11.2 MHz, PM 68°.
* **Quantizer:** a StrongARM comparator clocked by `clk`, followed by a retiming flip-flop on a delayed clock `clk_d`.
  * `clk_d` comes from 16 standard-cell delay gates, about 6 ns at tt.
  * This sets the excess loop delay (ELD) that the loop is designed for (window 3–20 ns).
* **Outer feedback: 8-tap FIR DAC.**
  * A 7-stage shift register (sky130_fd_sc_hd flip-flops on `clk_d`) delays the bit in $T_s = 100$ ns steps.
  * Each of the 8 taps drives a 1.2 MΩ resistor per side into the OTA1 virtual ground through an inverter powered from VREF.
  * The FIR places notches at multiples of $f_s/8$ and reduces the high-frequency step that OTA1 has to absorb.
* **Inner network: 6 taps** (taps 0, 2, 3, 4, 5 and 6 of the same shift register), with resistors of 185 kΩ to 3.3 MΩ into the OTA2 virtual ground. This network compensates the loop for the delay of the FIR.
* **References and bias:**
  * VREF = 2·VCM ≈ 1.49 V is generated on chip by a buffer (NMOS-LVT pair, PMOS output, resistive divider) with 3.6 pF decoupling.
  * A beta-multiplier bias generator supplies all bias currents.
  * The only external reference is VCM on `ua[2]`.
* All resistors are high-sheet poly (`xhigh_po`) and all capacitors are MIM.

### Simulated performance (tt, 27 °C, 1.8 V, −6 dBFS, $f_{in}$ = 4.88 kHz)

| | Schematic | Post-layout (full-chip RC extraction) |
|---|---|---|
| SQNR (quantization only) | 106–111 dB | 106 dB |
| HD3 | −84 dBc (−87 dBc with linear resistors) | −88 dBc (linear resistors) |
| SNDR (no thermal noise) | 83–87 dB | 88 dB (linear resistors) |
| Thermal + flicker noise, 20 Hz–19.5 kHz | SNR 83 dB (DR 89 dB) | – |
| Power (VDD 1.8 V, incl. VREF buffer) | ≈ 0.50 mW | ≈ 0.47 mW |

* Post-layout: the extracted netlist of the whole chip (all R and C parasitics, VREF buffer, bias), with the digital part modelled behaviourally. The `xhigh_po` resistors are simulated with their nominal value and parasitic capacitance but without their voltage coefficient, and the schematic was re-run with the same model for a fair comparison (−87 dBc). In the schematic, the voltage coefficient costs about 3–4 dB of HD3, so an HD3 of about −84 to −85 dBc is expected on silicon.
* Post-layout the loop is stable with no metastable decisions; peak integrator swings are 0.95 V / 0.80 V differential and VREF averages 1.493 V.
* The expected SNDR including noise is about 80 dB.

### Corners, overload and recovery

All transistor-level, −6 dBFS, without thermal noise. The `clk_d` delay is set to the value of each corner.

| Corner | Netlist | SNDR | HD3 | Peak swings $y_1$ / $y_2$ | Power |
|---|---|---|---|---|---|
| tt / 27 °C / 1.8 V | post-layout | 88 dB | −88 dBc | 0.95 / 0.80 V | 0.47 mW |
| ss / −40 °C / 1.62 V | post-layout | 83 dB | −84 dBc | 0.95 / 0.74 V | 0.27 mW |
| ff / 125 °C / 1.98 V | post-layout | 78 dB | −78 dBc | 0.97 / 0.93 V | 0.71 mW |
| sf / −40 °C / 1.62 V | schematic | 79 dB | −79 dBc | 0.97 / 0.73 V | 0.25 mW |
| ss, R/C high (+8 % R, +12 % C) / −40 °C / 1.62 V | schematic | 80 dB | −80 dBc | 0.95 / 0.65 V | 0.28 mW |
| ff, R/C low (−8 % R, −12 % C) / 125 °C / 1.98 V | schematic | 79 dB | −79 dBc | 0.97 / 1.17 V | 0.81 mW |

* No ambiguous comparator decisions in any corner. Including thermal noise, the worst-case SNDR is expected to be about 76–77 dB.
* Post-layout corners use linear resistors (see above); the schematic corners use the full `xhigh_po` model.
* Overload (tt): the loop stays stable up to −2 dBFS, but OTA1 approaches its output swing limit. SNDR is 71 dB at −3 dBFS and 63 dB at −2 dBFS, so the useful input range is about −3 dBFS.
* Recovery (tt): after 60 µs at 0 dBFS (both integrators clip) the input drops to −6 dBFS. The integrator swings return to normal within about 10 µs, and the filtered output reaches its steady-state error and gain within 25 µs.

## How to test

1. **Power and reference**
   * Apply VDD = 1.8 V.
   * Drive `ua[2]` with **VCM = 0.75 V** from a low-impedance source, decoupled with ≥100 nF to ground.
   * VREF is derived from VCM on chip, so VCM noise and accuracy set the full scale: full scale is ±VREF differential ≈ ±1.5 V.
2. **Clock**
   * Drive `clk` with a 10 MHz, 0–1.8 V square wave at 50 % duty cycle.
   * Clock jitter adds directly to the in-band noise, so use a clean source.
3. **Input**
   * Apply a differential signal centred at 0.75 V: `ua[0]` = 0.75 V + v/2 and `ua[1]` = 0.75 V − v/2.
   * Each input is a 150 kΩ resistor into a virtual ground at about 0.75 V.
   * 0 dBFS corresponds to 0.75 V peak per side (1.5 V peak differential).
   * The nominal test level is −6 dBFS: 0.375 V peak per side, $f_{in}$ ≤ 19.5 kHz.
4. **Output**
   * Capture `uo_out[0]` (Qp) and `uo_out[1]` (Qn = complement) at every clock period with a logic analyzer or FPGA.
   * Sample near the falling edge of `clk`, because the outputs change about 6–8 ns after the rising edge.
5. **Decimation**
   * Map the bit to ±1 and apply a sinc³ or other low-pass decimation filter with OSR = 256.
   * Alternatively, take an FFT of ≥ 16 k bits with a Blackman-Harris window and integrate the noise from DC to 19.53 kHz.

## External hardware

* A low-noise 0.75 V reference for `ua[2]`, such as a resistive divider from a clean supply with an op-amp buffer and decoupling.
* A differential signal source, or a single-ended-to-differential driver, centred at 0.75 V and able to drive 150 kΩ per side.
* A 10 MHz low-jitter clock, plus an FPGA or logic analyzer to capture `uo_out[0]` / `uo_out[1]`.
