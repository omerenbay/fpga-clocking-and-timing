`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench   : stopwatch_tb
// Description : With the real parameters one "second" is 100_000_000 input
//               clocks, too long to simulate. The two CLK_DIV values are
//               therefore scaled down by the same factor (50_000), so the
//               200:1 ratio between refresh and count clocks is kept:
//
//                   CLK_DIV_1HZ   = 1000 -> one "second" = 2000 clk = 20 us
//                   CLK_DIV_200HZ = 5    -> one refresh   = 10 clk   = 100 ns
//
//               The testbench also acts as a "virtual display": it reads AN
//               and CAT, decodes the segments back to digits and prints the
//               4-digit number whenever it changes. Tested:
//                 1) reset at start  -> display 0000
//                 2) counting        -> 0001, 0002, ...
//                 3) reset mid-run   -> back to 0000, counting again
//                 4) roll-over       -> 9998, 9999, 0000, 0001
//////////////////////////////////////////////////////////////////////////////////

module stopwatch_tb;

    localparam [27:0] SIM_CLK_DIV_1HZ   = 28'd1000;
    localparam [27:0] SIM_CLK_DIV_200HZ = 28'd5;
    localparam        ONE_SECOND_NS     = 2 * 1000 * 10;     // 20_000 ns

    reg        clk_in = 1'b0;
    reg        rst    = 1'b1;
    wire [7:0] AN;         // Anode  : select 7-segment displays
    wire [6:0] CAT;        // Cathode: select 7-segment LEDs

    stopwatch #(
        .CLK_DIV_1HZ   (SIM_CLK_DIV_1HZ),
        .CLK_DIV_200HZ (SIM_CLK_DIV_200HZ)
    ) STW
    (
        .clk_in (clk_in),
        .rst    (rst),
        .AN     (AN),
        .CAT    (CAT)
    );

    always #5 clk_in = ~clk_in;     // 100 MHz

    //--------------------------------------------------------------------------
    // Stimulus
    //--------------------------------------------------------------------------
    initial
    begin
        $timeformat(-9, 0, " ns", 12);   // print times in ns
        // 1) reset at start
        repeat (100) @(posedge clk_in);
        rst = 1'b0;

        // 2) count for 12 "seconds"
        #(12 * ONE_SECOND_NS);

        // 3) reset in the middle of counting, then count 3 more "seconds"
        $display("t=%t : rst = 1", $time);
        rst = 1'b1;
        repeat (100) @(posedge clk_in);
        rst = 1'b0;
        $display("t=%t : rst = 0", $time);
        #(3 * ONE_SECOND_NS + 1000);

        // 4) roll-over: load 9997 into the counter (simulation only),
        //    right after a 1 Hz edge, then watch 9998 -> 9999 -> 0000 -> 0001
        @(posedge STW.clk_out1);
        #1 STW.cnt = 14'd9997;
        $display("t=%t : counter loaded with 9997 to test roll-over", $time);
        #(4 * ONE_SECOND_NS + 1000);

        $display("Simulation finished at %t", $time);
        $finish;
    end

    //--------------------------------------------------------------------------
    // Virtual 7-segment display
    //--------------------------------------------------------------------------
    function [3:0] segments_to_digit (input [6:0] segments);
        case (segments)
            7'b0000001: segments_to_digit = 4'd0;
            7'b1001111: segments_to_digit = 4'd1;
            7'b0010010: segments_to_digit = 4'd2;
            7'b0000110: segments_to_digit = 4'd3;
            7'b1001100: segments_to_digit = 4'd4;
            7'b0100100: segments_to_digit = 4'd5;
            7'b0100000: segments_to_digit = 4'd6;
            7'b0001111: segments_to_digit = 4'd7;
            7'b0000000: segments_to_digit = 4'd8;
            7'b0000100: segments_to_digit = 4'd9;
            default:    segments_to_digit = 4'hF;   // invalid pattern
        endcase
    endfunction

    reg [3:0]  digit_ones, digit_tens, digit_hundreds, digit_thousands;
    reg [15:0] scan_value      = 16'hFFFF;   // value of the last full scan
    reg [15:0] previous_scan   = 16'hFFFF;
    reg [15:0] printed_value   = 16'hFFFF;

    // AN and CAT change at the rising edge of clk_out200, so they are read
    // in the middle of the refresh period (falling edge).
    always @(negedge STW.clk_out200)
    begin
        if (!rst)
        begin
            case (AN)
                8'b1111_1110: digit_ones      = segments_to_digit(CAT);
                8'b1111_1101: digit_tens      = segments_to_digit(CAT);
                8'b1111_1011: digit_hundreds  = segments_to_digit(CAT);
                8'b1111_0111:
                begin
                    // a full scan of the 4 digits is complete
                    digit_thousands = segments_to_digit(CAT);
                    previous_scan   = scan_value;
                    scan_value      = {digit_thousands, digit_hundreds, digit_tens, digit_ones};
                    // print only when two scans agree (a count change that
                    // happens in the middle of a scan is ignored)
                    if (scan_value == previous_scan && scan_value != printed_value)
                    begin
                        printed_value = scan_value;
                        $display("t=%t : DISPLAY = %h   (cnt = %0d)", $time, printed_value, STW.cnt);
                    end
                end
                default: ;
            endcase
        end
    end

endmodule
