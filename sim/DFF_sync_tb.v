`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench   : DFF_sync_tb
// Description : clk period = 10 ns, rising edges at 5, 15, 25, ... ns.
//               Stimuli are changed BETWEEN clock edges so it is easy to see
//               that Q only changes at rising edges (also for reset).
//
//   t =  0 : rst = 1                -> Q = 0 at 5 ns
//   t = 12 : D = 1, rst still 1     -> Q stays 0 at 15 ns (reset has priority)
//   t = 22 : rst = 0                -> Q = 1 at 25 ns
//   t = 33 : D = 0                  -> Q = 0 at 35 ns
//   t = 41..44 : D pulse            -> NOT captured (no edge while D = 1)
//   t = 48 : D = 1                  -> Q = 1 at 55 ns
//   t = 62 : rst = 1 (mid-cycle)    -> Q still 1 until 65 ns, then 0
//   t = 68 : rst = 0                -> Q = 1 at 75 ns
//   t = 82..84 : short rst pulse    -> MISSED, Q stays 1 (no edge during pulse)
//////////////////////////////////////////////////////////////////////////////////

module DFF_sync_tb;

    reg  clk = 1'b0;
    reg  rst = 1'b1;
    reg  D   = 1'b0;
    wire Q;

    DFF_sync uut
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
        #10 rst = 1'b0;     // t = 22
        #11 D   = 1'b0;     // t = 33
        #8  D   = 1'b1;     // t = 41
        #3  D   = 1'b0;     // t = 44
        #4  D   = 1'b1;     // t = 48
        #14 rst = 1'b1;     // t = 62
        #6  rst = 1'b0;     // t = 68
        #14 rst = 1'b1;     // t = 82
        #2  rst = 1'b0;     // t = 84
        #16 $finish;        // t = 100
    end

endmodule
