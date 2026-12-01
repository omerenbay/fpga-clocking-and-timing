## stopwatch - Nexys A7 (50T and 100T have the same pinout)
## Based on the stopwatch_nexsys_a7_100T.xdc given on Ninova (only used lines kept)

## Clock signal: 100 MHz oscillator on pin E3 (primary clock)
set_property -dict { PACKAGE_PIN E3    IOSTANDARD LVCMOS33 } [get_ports { clk_in }]; #IO_L12P_T1_MRCC_35 Sch=clk100mhz
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports { clk_in }];

## Generated clocks (outputs of the counter-based clock dividers)
##   -source     : the pin the divided clock is derived from (clock pin of the
##                 divider flip-flop, driven by clk_in)
##   -divide_by  : f_in / f_out = 2 * CLK_DIV
##   target      : the Q pin of the flip-flop that produces the new clock
## Instance names (CLKDIV1, CLKDIV200) must match the names in stopwatch.v /
## the synthesized netlist.
create_generated_clock -name clk1Hz   -source [get_pins CLKDIV1/clk_out_reg/C]   -divide_by 100000000 [get_pins CLKDIV1/clk_out_reg/Q];
create_generated_clock -name clk200Hz -source [get_pins CLKDIV200/clk_out_reg/C] -divide_by 500000    [get_pins CLKDIV200/clk_out_reg/Q];

## clk_out is also used as DATA: it is fed back to its own flip-flop to be
## toggled (clk_out_reg/Q -> LUT -> clk_out_reg/D). Because the generated clock
## is defined on that Q pin, Vivado also times this feedback as a path launched
## by clk1Hz / clk200Hz and captured by sys_clk_pin, and reports a FALSE hold
## violation (WHS ~ -59 ns, 1 endpoint). The real path (launched by sys_clk_pin
## at clk_out_reg/C) is already analysed inside sys_clk_pin and passes.
## These are the only paths from the generated clocks to sys_clk_pin, so they
## can be ignored safely:
set_false_path -from [get_clocks clk1Hz]   -to [get_clocks sys_clk_pin];
set_false_path -from [get_clocks clk200Hz] -to [get_clocks sys_clk_pin];

## 7 segment display - cathodes, CAT = {CA, CB, CC, CD, CE, CF, CG}
set_property -dict { PACKAGE_PIN T10   IOSTANDARD LVCMOS33 } [get_ports { CAT[6] }]; #IO_L24N_T3_A00_D16_14 Sch=ca
set_property -dict { PACKAGE_PIN R10   IOSTANDARD LVCMOS33 } [get_ports { CAT[5] }]; #IO_25_14 Sch=cb
set_property -dict { PACKAGE_PIN K16   IOSTANDARD LVCMOS33 } [get_ports { CAT[4] }]; #IO_25_15 Sch=cc
set_property -dict { PACKAGE_PIN K13   IOSTANDARD LVCMOS33 } [get_ports { CAT[3] }]; #IO_L17P_T2_A26_15 Sch=cd
set_property -dict { PACKAGE_PIN P15   IOSTANDARD LVCMOS33 } [get_ports { CAT[2] }]; #IO_L13P_T2_MRCC_14 Sch=ce
set_property -dict { PACKAGE_PIN T11   IOSTANDARD LVCMOS33 } [get_ports { CAT[1] }]; #IO_L19P_T3_A10_D26_14 Sch=cf
set_property -dict { PACKAGE_PIN L18   IOSTANDARD LVCMOS33 } [get_ports { CAT[0] }]; #IO_L4P_T0_D04_14 Sch=cg

## 7 segment display - anodes
set_property -dict { PACKAGE_PIN J17   IOSTANDARD LVCMOS33 } [get_ports { AN[0] }]; #IO_L23P_T3_FOE_B_15 Sch=an[0]
set_property -dict { PACKAGE_PIN J18   IOSTANDARD LVCMOS33 } [get_ports { AN[1] }]; #IO_L23N_T3_FWE_B_15 Sch=an[1]
set_property -dict { PACKAGE_PIN T9    IOSTANDARD LVCMOS33 } [get_ports { AN[2] }]; #IO_L24P_T3_A01_D17_14 Sch=an[2]
set_property -dict { PACKAGE_PIN J14   IOSTANDARD LVCMOS33 } [get_ports { AN[3] }]; #IO_L19P_T3_A22_15 Sch=an[3]
set_property -dict { PACKAGE_PIN P14   IOSTANDARD LVCMOS33 } [get_ports { AN[4] }]; #IO_L8N_T1_D12_14 Sch=an[4]
set_property -dict { PACKAGE_PIN T14   IOSTANDARD LVCMOS33 } [get_ports { AN[5] }]; #IO_L14P_T2_SRCC_14 Sch=an[5]
set_property -dict { PACKAGE_PIN K2    IOSTANDARD LVCMOS33 } [get_ports { AN[6] }]; #IO_L23P_T3_35 Sch=an[6]
set_property -dict { PACKAGE_PIN U13   IOSTANDARD LVCMOS33 } [get_ports { AN[7] }]; #IO_L23N_T3_A02_D18_14 Sch=an[7]

## Reset: BTNU (up button)
set_property -dict { PACKAGE_PIN M18   IOSTANDARD LVCMOS33 } [get_ports { rst }]; #IO_L4N_T0_D05_14 Sch=btnu
