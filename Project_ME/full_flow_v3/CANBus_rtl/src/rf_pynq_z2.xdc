# ============================================================================
# Constraints - Random Forest AXI-Stream IP for PYNQ-Z2
# ============================================================================
#
# This source is now an IP-style AXI-Stream block:
#   - clock      : s_axis_aclk
#   - reset      : s_axis_aresetn
#   - data path  : s_axis_tdata / tkeep / tvalid / tlast / tready
#
# It is intended to be instantiated inside Vivado Block Design and connected
# to PS/DMA/GPIO internally, not mapped directly to board IO pins.
#
# Therefore:
#   1. Do NOT constrain AXI-stream ports to PACKAGE_PINs here.
#   2. Do NOT constrain old UART/LED/reset ports here, because they no longer
#      exist on the current top-level.
#   3. Only keep a clock constraint when this module is synthesized as a
#      standalone top.
#
# If this IP is used inside a block design, the PS FCLK / AXI infrastructure
# will usually provide the timing automatically and this file can remain minimal.

# ---------------------------------------------------------------------------
# AXI stream clock
# ---------------------------------------------------------------------------
# Apply the clock only when s_axis_aclk exists at the current synthesis level.
# 10ns = 100 MHz, matching the common PYNQ-Z2 PL clock setup.
create_clock -period 10.000 -name s_axis_aclk [get_ports s_axis_aclk]

# ---------------------------------------------------------------------------
# AXI reset
# ---------------------------------------------------------------------------
# s_axis_aresetn is asynchronous active-low reset from the AXI domain.
# No PACKAGE_PIN constraint is added because it should be routed internally.

# ---------------------------------------------------------------------------
# Notes
# ---------------------------------------------------------------------------
# If you later wrap this IP with a board-level top module that exposes GPIO or
# LEDs to physical pins, place those PACKAGE_PIN constraints in the wrapper XDC,
# not in this IP-local XDC file.
