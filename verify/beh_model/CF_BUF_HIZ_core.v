`timescale 1ns / 1ps

// Ideal functional model of analog leaf CF_BUF_HIZ_core.
// Drop this file in place of hdl/gl/CF_BUF_HIZ_core.v for simulation.
// Do not add it to OpenLane VERILOG_FILES.
//
// Assumed protocol (ideal, not silicon-verified), from the vendor behavioral
// model of s8hizbuf_pumptop:
//   * bypass_p high → out1 follows vinp1
//   * otherwise out1 follows vinp1 only when pd is low, enable_hv is high,
//     and disable_p is low; else out1 is high-Z
//   * out2 follows the same rules with vinp2, bypass_n, and disable_n
// Gain, chop, lpwr, rail, and rc are not modeled.
// vpwr and vgnd are the chip rails. vpb and vnb are tied inside the wrap.
// vpwr_core, vpwr_acore, vpwrb, vpwrb_clk, vgnd1, and vgnd_core stay separate.

module CF_BUF_HIZ_core (
    out1,
    out2,
    lpwr,
    disable_p,
    disable_n,
    rail,
    rc,
    vgnd,
    vgnd1,
    vgnd_core,
    vinp1,
    vinp2,
    vnb,
    vpb,
    vpwr,
    vpwr_core,
    vpwrb,
    clk_chop,
    gain,
    iref,
    iref_casc,
    vpwrb_clk,
    enable_hv,
    pd,
    bypass_p,
    bypass_n,
    vcm,
    vpwr_acore
);
    output out1;
    output out2;
    input lpwr;
    input disable_p;
    input disable_n;
    input rail;
    input rc;
    inout vgnd;
    inout vgnd1;
    inout vgnd_core;
    input vinp1;
    input vinp2;
    inout vnb;
    inout vpb;
    inout vpwr;
    inout vpwr_core;
    inout vpwrb;
    input clk_chop;
    input [1:0] gain;
    inout iref;
    inout iref_casc;
    inout vpwrb_clk;
    input enable_hv;
    input pd;
    input bypass_p;
    input bypass_n;
    inout vcm;
    inout vpwr_acore;

    assign out1 = (bypass_p == 0)
        ? ((pd == 0 && enable_hv == 1) ? ((disable_p == 0) ? vinp1 : 1'bz) : 1'bz)
        : vinp1;
    assign out2 = (bypass_n == 0)
        ? ((pd == 0 && enable_hv == 1) ? ((disable_n == 0) ? vinp2 : 1'bz) : 1'bz)
        : vinp2;

endmodule
