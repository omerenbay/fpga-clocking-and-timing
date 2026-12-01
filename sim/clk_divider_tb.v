`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench   : clk_divider_tb
// Description : 100 MHz input clock (period 10 ns) drives one clk_divider.
//               Run the simulation THREE times, each time with a different
//               CLK_DIV value below (f_out = f_in / (2 * CLK_DIV)):
//
//                   CLK_DIV = 50          -> 1 MHz  (period 1 us)
//                   CLK_DIV = 500_000     -> 100 Hz (period 10 ms)
//                   CLK_DIV = 50_000_000  -> 1 Hz   (period 1 s)
//
//               Timeline (T = expected output period):
//                 0      : rst = 1 for 5 input clocks (output must be 0)
//                 0.5 T  : first rising edge of clk_out
//                 1.5 T  : second rising edge -> period, high time, duty printed
//                 2.0 T  : two full periods finished
//                 2.6 T  : rst = 1 while clk_out is HIGH -> clk_out must go to 0
//                          at the next clk_in edge (synchronous reset)
//                 2.7 T  : end
//
//               The results are printed in the Tcl console with PASS / FAIL.
//               In Vivado press "Run All"; it stops at $finish.
//////////////////////////////////////////////////////////////////////////////////

module clk_divider_tb;

    //======== change this value for each run: 50, 500_000, 50_000_000 ========
    parameter  [27:0] CLK_DIV = 28'd50;
    //=========================================================================

    localparam real   CLK_IN_PERIOD_NS   = 10.0;                          // 100 MHz
    localparam real   EXPECTED_PERIOD_NS = 2.0 * CLK_DIV * CLK_IN_PERIOD_NS;
    localparam real   EXPECTED_FREQ_HZ   = 1.0e9 / EXPECTED_PERIOD_NS;

    reg  clk_in = 1'b0;
    reg  rst    = 1'b1;
    wire clk_out;

    always #(CLK_IN_PERIOD_NS / 2) clk_in = ~clk_in;

    clk_divider #(
        .CLK_DIV (CLK_DIV)
    ) CLKDIV
    (
        .clk_in  (clk_in),
        .rst     (rst),
        .clk_out (clk_out)
    );

    //--------------------------------------------------------------------------
    // Measurement
    //--------------------------------------------------------------------------
    realtime first_rise_time  = 0;
    realtime second_rise_time = 0;
    realtime first_fall_time  = 0;

    initial
    begin
        $timeformat(-9, 0, " ns", 14);   // print times in ns
        $display("CLK_DIV = %0d -> expected f_out = %0.3f Hz, period = %0.0f ns",
                 CLK_DIV, EXPECTED_FREQ_HZ, EXPECTED_PERIOD_NS);

        // 1) reset at start
        repeat (5) @(posedge clk_in);
        $display("t=%t : during reset clk_out = %b (expected 0)", $time, clk_out);
        #1 rst = 1'b0;

        // 2) measure the first two rising edges and the falling edge between
        @(posedge clk_out) first_rise_time  = $realtime;
        @(negedge clk_out) first_fall_time  = $realtime;
        @(posedge clk_out) second_rise_time = $realtime;

        $display("t=%t : measured period = %0.0f ns, high time = %0.0f ns, duty = %0.1f %%, f_out = %0.3f Hz",
                 $time,
                 second_rise_time - first_rise_time,
                 first_fall_time  - first_rise_time,
                 100.0 * (first_fall_time - first_rise_time) / (second_rise_time - first_rise_time),
                 1.0e9 / (second_rise_time - first_rise_time));

        if ((second_rise_time - first_rise_time) == EXPECTED_PERIOD_NS &&
            (first_fall_time  - first_rise_time) == EXPECTED_PERIOD_NS / 2)
            $display(">>> PASS: frequency and 50 %% duty cycle are correct");
        else
            $display(">>> FAIL: expected period %0.0f ns", EXPECTED_PERIOD_NS);

        // 3) let the second period finish, wait until clk_out is high again
        @(posedge clk_out);
        #(EXPECTED_PERIOD_NS / 10);

        // 4) reset while clk_out is high (between clk_in edges)
        #3 rst = 1'b1;
        $display("t=%t : rst = 1 while clk_out = %b", $time, clk_out);
        @(posedge clk_in) #1;
        $display("t=%t : after next clk_in edge clk_out = %b (expected 0)", $time, clk_out);
        repeat (4) @(posedge clk_in);
        #1 rst = 1'b0;

        #(EXPECTED_PERIOD_NS / 10);
        $display("Simulation finished at %t", $time);
        $finish;
    end

endmodule
