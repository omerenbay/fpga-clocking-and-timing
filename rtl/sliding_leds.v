`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module      : sliding_leds
// Description : One lit LED that moves left across 16 LEDs. After LED[15] it
//               wraps back to LED[0] (rotate left).
//
//               CLK_DIV = system clock cycles between two moves at the lowest
//               speed (10 Hz). 100 MHz / 10 Hz = 10_000_000 cycles.
//
//                 SW = 2'b00 -> pause (LED pattern is held)
//                 SW = 2'b01 -> 10 Hz : threshold = CLK_DIV       (10_000_000)
//                 SW = 2'b10 -> 20 Hz : threshold = CLK_DIV / 2   ( 5_000_000)
//                 SW = 2'b11 -> 50 Hz : threshold = CLK_DIV / 5   ( 2_000_000)
//
//               Every clk the counter is incremented; when it reaches
//               threshold - 1 it is cleared and LED is rotated one position.
//               10_000_000 < 2^24 = 16_777_216, so 24 bits are enough.
//////////////////////////////////////////////////////////////////////////////////

module sliding_leds #(
    parameter [23:0] CLK_DIV = 24'd10_000_000    // cycles per move at 10 Hz
)
(
    input             clk,
    input             rst,      // active-high, synchronous
    input      [1:0]  SW,       // speed select
    output reg [15:0] LED
);

    reg [23:0] counter;
    reg [23:0] threshold;

    // Speed selection (combinational): number of clk cycles per LED move
    always @(*)
    begin
        case (SW)
            2'b01:   threshold = CLK_DIV;        // 10 Hz
            2'b10:   threshold = CLK_DIV / 2;    // 20 Hz
            2'b11:   threshold = CLK_DIV / 5;    // 50 Hz
            default: threshold = CLK_DIV;        // 2'b00: pause, value unused
        endcase
    end

    always @(posedge clk)
    begin
        if (rst)
        begin
            counter <= 24'd0;
            LED     <= 16'h0001;                 // only LED[0] on
        end
        else if (SW == 2'b00)
        begin
            // Pause: keep counter and LED as they are
            counter <= counter;
            LED     <= LED;
        end
        else if (counter >= threshold - 1)
        begin
            // ">=" instead of "==": if the speed is switched from 10 Hz to
            // 50 Hz while counter is already above the new threshold, the
            // counter is cleared at once instead of running up to 2^24.
            counter <= 24'd0;
            LED     <= {LED[14:0], LED[15]};     // rotate left
        end
        else
        begin
            counter <= counter + 1'b1;
        end
    end

endmodule
