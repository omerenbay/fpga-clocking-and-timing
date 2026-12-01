## DFF_sync / DFF_async - timing only (no pin locations, no bitstream)
## Defines clk as a 100 MHz clock so that Vivado can analyse the flip-flop.
## Without it the methodology check reports TIMING-17
## "Non-clocked sequential cell: The clock pin Q_reg/C is not reached by a timing clock".
create_clock -name clk -period 10.000 -waveform {0 5} [get_ports { clk }];
