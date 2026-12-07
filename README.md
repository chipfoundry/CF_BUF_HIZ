# CF_BUF_HIZ

> Rail-to-rail differential buffer

The public GDS is an abstract; ChipFoundry substitutes protected full
geometry at tapeout.

This package ships an SRAM-style PG wrap `CF_BUF_HIZ` around analog leaf
`CF_BUF_HIZ_core`.

## Overview

`CF_BUF_HIZ` is a SkyWater 130 nm hard macro: a rail-to-rail differential
buffer with a negative-supply input. Instantiate `CF_BUF_HIZ`.

Macro size is 621 × 440 µm (15 µm halo around analog leaf 591 × 410 µm).
Customer PG for chip PDN is `vpwr` / `vgnd`. Well taps `vpb` / `vnb` are tied
inside the wrap.

`vpwr_core`, `vpwr_acore`, `vpwrb`, `vpwrb_clk`, `vgnd1`, and `vgnd_core` are
separate analog rails. Connect them in the customer design. They are not
shorted to chip `vpwr` / `vgnd`.

## Installation

```bash
pip install cf-ipm
ipm install CF_BUF_HIZ --version 0.2.10
```

Use `hdl/gl/CF_BUF_HIZ.v` as the customer blackbox, `layout/lef/CF_BUF_HIZ.lef`
for P&R, and `layout/gds/CF_BUF_HIZ.gds` / `layout/mag/CF_BUF_HIZ.mag` for the
public wrap. `CF_BUF_HIZ_core` is the analog leaf (empty Verilog, pin-only
abstract). ChipFoundry substitutes vault GDS into `CF_BUF_HIZ_core` at tapeout.
P&R uses the wrap LEF (`vpwr` / `vgnd` only for chip PDN).

## Features

- Differential inputs `vinp1` / `vinp2` and outputs `out1` / `out2`
- Gain select `gain[1:0]` and chop clock `clk_chop`
- Power-down `pd`, enables `enable_hv`, and path disables `disable_p` / `disable_n`
- Bypass `bypass_p` / `bypass_n`
- Customer cell `CF_BUF_HIZ` 621 × 440 µm (15 µm halo around analog leaf 591 × 410 µm)
- Chip PDN is `vpwr` / `vgnd`. Well taps `vpb` / `vnb` are tied inside the wrap.

## Pinout

Customer documentation includes a pinout of the integration cell only.
Internal schematics and architecture block diagrams are not published.

![CF_BUF_HIZ pinout](doc/generated/CF_BUF_HIZ_pinout.svg)

Pin names and directions match the public wrap (`layout/lef/CF_BUF_HIZ.lef`)
and the blackbox stub (`hdl/gl/CF_BUF_HIZ.v`).

## Pin Description

Directions and widths are taken from the shipped Verilog in `hdl/gl/CF_BUF_HIZ.v`.

| Name | Direction | Width | Description |
|---|---|---:|---|
| `out1` | output | 1 | Positive-path output. Follows `vinp1` when enabled. |
| `out2` | output | 1 | Negative-path output. Follows `vinp2` when enabled. |
| `vinp1` | input | 1 | Positive-path input. |
| `vinp2` | input | 1 | Negative-path input. |
| `gain` | input | 2 | Gain select. |
| `clk_chop` | input | 1 | Chop clock. |
| `pd` | input | 1 | Power-down. |
| `enable_hv` | input | 1 | Enable. |
| `disable_p` | input | 1 | Disable the positive path. |
| `disable_n` | input | 1 | Disable the negative path. |
| `bypass_p` | input | 1 | Bypass the positive path (`out1` follows `vinp1`). |
| `bypass_n` | input | 1 | Bypass the negative path (`out2` follows `vinp2`). |
| `lpwr` | input | 1 | Input. Not modeled in the ideal sim. |
| `rail` | input | 1 | Input. Not modeled in the ideal sim. |
| `rc` | input | 1 | Input. Not modeled in the ideal sim. |
| `iref` | inout | 1 | Analog reference. |
| `iref_casc` | inout | 1 | Analog reference. |
| `vcm` | inout | 1 | Analog input. |
| `vpwr_core` | inout | 1 | Separate analog supply. Not chip PDN. |
| `vpwr_acore` | inout | 1 | Separate analog supply. Not chip PDN. |
| `vpwrb` | inout | 1 | Separate analog supply. Not chip PDN. |
| `vpwrb_clk` | inout | 1 | Separate analog supply. Not chip PDN. |
| `vgnd1` | inout | 1 | Separate ground. Not chip `vgnd`. |
| `vgnd_core` | inout | 1 | Separate ground. Not chip `vgnd`. |
| `vpwr` | input | 1 | Chip supply. |
| `vgnd` | input | 1 | Chip ground. |

`CF_BUF_HIZ_core` also has well taps `vpb` / `vnb`. The wrap ties
`.vpb(vpwr)` and `.vnb(vgnd)`. Do not connect those pins at chip level.

In OpenLane / LibreLane, hook chip PDN with
`PDN_MACRO_CONNECTIONS: "u_cf_buf_hiz vccd1 vssd1 vpwr vgnd"` and connect
`.vpwr(vccd1)`, `.vgnd(vssd1)` under `USE_POWER_PINS`. Do not list `vpb` /
`vnb` on the wrapper instance. Connect `vpwr_core`, `vpwr_acore`, `vpwrb`,
`vpwrb_clk`, `vgnd1`, and `vgnd_core` as analog signals.

## Limitations and Open Issues

- Verilog in `hdl/gl/CF_BUF_HIZ.v` is a structural wrap around
  `CF_BUF_HIZ_core`. P&R uses the empty `hdl/gl` blackbox. Functional sim
  uses `verify/beh_model/CF_BUF_HIZ_core.v` (ideal buffer, not SPICE).
- Liberty is not in this wrap drop. P&R uses the wrap LEF.
- Gain, chop, `lpwr`, `rail`, and `rc` are ports on the macro and are not
  modeled in the ideal sim.

## Tapeout History

| Version | Date | Notes |
|---|---|---|
| 0.2.0 | 2026-09-05 | SRAM-style PG wrap around analog leaf `CF_BUF_HIZ_core`. |
| 0.2.1 | 2026-09-18 | One Magic extract label per pin; do not east-extend disconnected analog slivers (`vbpt`). |
| 0.2.2 | 2026-09-19 | Fill waffle pin holes; grow `ibias` wrap seed for via2; relocate `vbpt` core label onto the vendor pad. |
| 0.2.3 | 2026-09-20 | Join split `ibias` and `vbpt` islands on wrap met3; ship an ideal `verify/beh_model` core. |
| 0.2.4 | 2026-09-21 | Core waffleDrop, inset dnwell, li/met1/met2 blockage, and slotted dummy poly/diff; strip solid analog plates. |
| 0.2.5 | 2026-09-25 | Core `cmm1`/`cmm2` waffleDrop (62/24, 105/52) so fillgen does not overwrite analog. LI fill-block remains `li1.blockage` 67/10. |
| 0.2.6 | 2026-09-25 | Customer README. Marketplace listing is published. No Liberty; functional sim uses `verify/beh_model`. |
| 0.2.7 | 2026-09-29 | Ship the public cell `s8hizbuf_pumptop` (591 × 410 µm leaf). Extra supplies stay customer signal ports. |
| 0.2.8 | 2026-10-02 | Core obstruction matches the vendor abstract. No BROS pins are tied inside the wrapper. |
| 0.2.9 | 2026-11-07 | Leaf GDS carries wafflefill so pre-merge density passes. WaffleDrop still keeps chip fill out of the block. |
| 0.2.10 | 2026-12-07 | Wafflefill removed inside the capacitor regions and on met4/met5. The met2 halo is sealed so parent routes cannot cross pin stems. The met3 fill and waffleDrop are kept. |
