`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench   : sliding_leds_tb
// Description : CLK_DIV is reduced from 10_000_000 to 100 for simulation, so
//               one move at 10 Hz takes 100 clocks (1 us) instead of 100 ms:
//                   10 Hz -> 100 clk, 20 Hz -> 50 clk, 50 Hz -> 20 clk
//
//               BEHAVIORAL simulation: the parameter is overridden below.
//
//               POST-IMPLEMENTATION timing simulation: the netlist has no
//               parameters any more, so the override must be removed. The
//               design is implemented once with the generic CLK_DIV=100 and
//               this file is compiled with the define POST_IMPL (see guide).
//               Stimulus and expected times are the same in both cases.
//
//               Sequence: reset -> 10 Hz -> 20 Hz -> 50 Hz -> pause -> 50 Hz
//               The time between two LED moves is measured and printed.
//////////////////////////////////////////////////////////////////////////////////

module sliding_leds_tb;

    localparam integer CLK_DIV       = 100;      // reduced for simulation
    localparam integer CLK_PERIOD_NS = 10;       // 100 MHz

    reg         clk = 1'b0;
    reg         rst = 1'b1;
    reg  [1:0]  SW  = 2'b00;
    wire [15:0] LED;

`ifdef POST_IMPL
    // gate-level netlist (implemented with CLK_DIV = 100): no override
    sliding_leds UUT
    (
        .clk (clk),
        .rst (rst),
        .SW  (SW),
        .LED (LED)
    );
`else
    sliding_leds #(
        .CLK_DIV (CLK_DIV)
    ) UUT
    (
        .clk (clk),
        .rst (rst),
        .SW  (SW),
        .LED (LED)
    );
`endif

    always #(CLK_PERIOD_NS / 2) clk = ~clk;

    //--------------------------------------------------------------------------
    // Stimulus. "Move time" at 10 Hz = CLK_DIV clocks.
    //--------------------------------------------------------------------------
    localparam integer MOVE_10HZ_NS = CLK_DIV * CLK_PERIOD_NS;
    localparam integer MOVE_20HZ_NS = MOVE_10HZ_NS / 2;
    localparam integer MOVE_50HZ_NS = MOVE_10HZ_NS / 5;

    // Number of moves in each mode
    localparam integer MOVES_10HZ = 4;
    localparam integer MOVES_20HZ = 4;
    localparam integer MOVES_50HZ = 6;
    localparam integer MOVES_WRAP = 20;          // enough to wrap LED[15] -> LED[0]

    initial
    begin
        $timeformat(-9, 0, " ns", 12);   // print times in ns
        // Reset for 200 ns. In the timing simulation the global set/reset
        // (GSR, glbl.v) is active for the first 100 ns, so reset must last
        // longer than that.
        // All inputs are changed at the FALLING edge of clk (middle of the
        // period): with real delays, changing them right after the rising
        // edge would violate setup/hold of the flip-flops (output = X).
        // All waits below are multiples of 10 ns, so they stay on falling edges.
        repeat (20) @(negedge clk);
        rst = 1'b0;

        SW = 2'b01;  $display("t=%t : SW = 01 (10 Hz)", $time);
        repeat (MOVES_10HZ) #(MOVE_10HZ_NS);

        SW = 2'b10;  $display("t=%t : SW = 10 (20 Hz)", $time);
        repeat (MOVES_20HZ) #(MOVE_20HZ_NS);

        SW = 2'b11;  $display("t=%t : SW = 11 (50 Hz)", $time);
        repeat (MOVES_50HZ) #(MOVE_50HZ_NS);

        SW = 2'b00;  $display("t=%t : SW = 00 (pause)", $time);
        #(MOVE_10HZ_NS);                             // nothing should move

        SW = 2'b11;  $display("t=%t : SW = 11 (50 Hz) again", $time);
        repeat (MOVES_WRAP) #(MOVE_50HZ_NS);         // wraps 15 -> 0

        $display("Simulation finished at %t", $time);
        $finish;
    end

    //--------------------------------------------------------------------------
    // Print each LED move and the time since the previous move
    //--------------------------------------------------------------------------
    realtime last_move_time = 0;

    always @(negedge rst) last_move_time = $realtime;

    // In the timing simulation the 16 LED bits do not change at exactly the
    // same moment (different routing delays), so short in-between values
    // (0 or 2 LEDs on) can appear. Only "exactly one LED on" values are printed:
    // x is a power of two  <=>  x != 0 and (x & (x-1)) == 0
    always @(LED)
    begin
        if (!rst && LED != 16'd0 && (LED & (LED - 16'd1)) == 16'd0)
        begin
            $display("t=%t : LED = %b   (%0.3f ns since previous move)",
                     $time, LED, $realtime - last_move_time);
            last_move_time = $realtime;
        end
    end

endmodule
