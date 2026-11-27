/*
 * Copyright (c) 2026 Orlando Arturo Palma León
 * SPDX-License-Identifier: Apache-2.0
 *
 * Blackbox / behavioral wrapper for TinyTapeout analog/mixed-signal integration:
 * Top-level cell: tt_um_ctsd_modulator (2x2 analog tile: 334.88 um x 225.76 um)
 * Physical implementation: gds/tt_um_ctsd_modulator.gds (v2: OTAs v2, on-chip VREF buffer and bias, 6-tap inner DAC)
 */

`default_nettype none

module tt_um_ctsd_modulator (
    input  wire       VGND,
    input  wire       VDPWR,
    input  wire [7:0] ui_in,    // Dedicated inputs (unused)
    output wire [7:0] uo_out,   // Dedicated outputs: uo_out[0] = Qp, uo_out[1] = Qn
    input  wire [7:0] uio_in,   // IOs: Input path (unused)
    output wire [7:0] uio_out,  // IOs: Output path (unused)
    output wire [7:0] uio_oe,   // IOs: Enable path (unused)
    inout  wire [7:0] ua,       // Analog pins: ua[0] = Vip, ua[1] = Vin, ua[2] = VCM (0.75 V)
    input  wire       ena,      // Always 1 when the design is powered
    input  wire       clk,      // 10 MHz sampling clock
    input  wire       rst_n     // Active-low reset (unused in custom analog macro)
);

endmodule
