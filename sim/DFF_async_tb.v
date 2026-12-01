`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench   : DFF_async_tb
// Description : Same timing as DFF_sync_tb, but rst is ACTIVE-LOW here
//               (rst = 0 means reset). Compare the two waveforms:
//
//   t =  0 : rst = 0                -> Q = 0 immediately (no edge needed)
//   t = 12 : D = 1, rst still 0     -> Q stays 0
//   t = 22 : rst = 1                -> Q = 1 at 25 ns
//   t = 33 : D = 0                  -> Q = 0 at 35 ns
//   t = 41..44 : D pulse            -> NOT captured
//   t = 48 : D = 1                  -> Q = 1 at 55 ns
//   t = 62 : rst = 0 (mid-cycle)    -> Q = 0 AT 62 ns (sync version: 65 ns)
//   t = 68 : rst = 1                -> Q = 1 at 75 ns
//   t = 82..84 : short rst pulse    -> Q = 0 at 82 ns (sync version missed it)
//                                      Q = 1 again at 85 ns
//////////////////////////////////////////////////////////////////////////////////

module DFF_async_tb;

    reg  clk = 1'b0;
    reg  rst = 1'b0;
    reg  D   = 1'b0;
    wire Q;

    DFF_async uut
    (
        .clk (clk),
        .rst (rst),
        .D   (D),
        .Q   (Q)
    );

    always #5 clk = ~clk;

    initial
    begin
        $timeformat(-9, 0, " ns", 12);   // print times in ns
        $monitor("t=%t  clk=%b rst=%b D=%b  Q=%b", $time, clk, rst, D, Q);

        #12 D   = 1'b1;
        #10 rst = 1'b1;     // t = 22  release reset
        #11 D   = 1'b0;     // t = 33
        #8  D   = 1'b1;     // t = 41
        #3  D   = 1'b0;     // t = 44
        #4  D   = 1'b1;     // t = 48
        #14 rst = 1'b0;     // t = 62  assert reset between edges
        #6  rst = 1'b1;     // t = 68
        #14 rst = 1'b0;     // t = 82  short reset pulse
        #2  rst = 1'b1;     // t = 84
        #16 $finish;        // t = 100
    end

endmodule
